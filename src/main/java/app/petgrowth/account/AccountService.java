package app.petgrowth.account;

import app.petgrowth.common.Actor;
import app.petgrowth.common.Api;
import app.petgrowth.common.Values;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Base64;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Pattern;

@Service
class AccountService {
    private static final String USER_COLUMNS = "id, account, password_hash, nickname, status, token_version, created_at";
    private static final String USER_SELECT = "SELECT " + USER_COLUMNS + " FROM `user`";
    private static final String ACTIVE_MEMBERSHIP = """
            SELECT f.id, f.name, m.role FROM family_member m
            JOIN family f ON f.id = m.family_id AND f.status = 1
            WHERE m.active_user_id = ?
            """;
    private static final String HISTORICAL_FAMILY = """
            SELECT CASE WHEN f.status = 0 AND (m.is_deleted = 0 OR m.deleted_at = f.dissolved_at)
                        THEN f.dissolved_at END AS dissolved_at
            FROM family_member m JOIN family f ON f.id = m.family_id
            WHERE m.user_id = ?
            ORDER BY m.id DESC LIMIT 1
            """;
    private static final Pattern PHONE = Pattern.compile("1[0-9]{10}");
    private static final Pattern EMAIL = Pattern.compile("[^\\s@]+@[^\\s@.]+(?:\\.[^\\s@.]+)+");
    private static final String LONG_HASH = "{bcrypt-sha256}";
    static final DateTimeFormatter DATE_TIME = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
    private static final RowMapper<User> USERS = (row, number) -> new User(
            row.getLong("id"), row.getString("account"), row.getString("password_hash"),
            row.getString("nickname"), row.getInt("status"), row.getLong("token_version"),
            row.getObject("created_at", LocalDateTime.class));

    private final JdbcTemplate jdbc;
    private final PasswordEncoder passwords;
    private final SessionTokens tokens;

    AccountService(JdbcTemplate jdbc, PasswordEncoder passwords, SessionTokens tokens) {
        this.jdbc = jdbc;
        this.passwords = passwords;
        this.tokens = tokens;
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public Map<String, Object> register(String account, String password, String nickname) {
        String normalized = normalizeAccount(account);
        if (normalized == null || normalized.length() < 4 || normalized.length() > 64
                || !(PHONE.matcher(normalized).matches() || EMAIL.matcher(normalized).matches())) {
            throw Api.fail(400, 10005, "请输入有效的手机号或邮箱");
        }
        if (password == null || length(password) < 8 || length(password) > 32
                || password.codePoints().noneMatch(Character::isLetter)
                || password.codePoints().noneMatch(Character::isDigit)) {
            throw Api.fail(400, 10005, "密码须为 8–32 位并包含字母及数字");
        }
        if (nickname != null && (nickname.isBlank() || length(nickname) > 32)) {
            throw Api.fail(400, 10005, "昵称须为 1–32 字");
        }
        String hash = password.getBytes(StandardCharsets.UTF_8).length > 72
                ? LONG_HASH + passwords.encode(digestPassword(password)) : passwords.encode(password);
        try {
            jdbc.update("INSERT INTO `user` (account, password_hash, nickname) VALUES (?, ?, ?)",
                    normalized, hash, nickname == null ? null : nickname.strip());
        } catch (DuplicateKeyException exception) {
            throw Api.fail(409, 10001, "账号已注册");
        }
        return loginResult(findUser(normalized), null);
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public Map<String, Object> login(String account, String password) {
        String normalized = normalizeAccount(account);
        User user = normalized == null || normalized.length() > 64 ? null : findUser(normalized);
        if (user == null || password == null || length(password) > 32 || !matches(password, user.passwordHash())) {
            throw Api.fail(401, 10002, "账号或密码不正确");
        }
        User current = findById(user.id(), true);
        if (current == null) {
            throw Api.fail(401, 10002, "账号或密码不正确");
        }
        requireEnabled(current);
        return loginResult(current, membership(current.id()));
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public Map<String, Object> refresh(String refreshToken) {
        SessionTokens.Claims claims = tokens.read(refreshToken, "refresh");
        User user = verifiedUser(claims, true);
        int consumed = jdbc.update("DELETE FROM refresh_session WHERE token_id = ? AND user_id = ? AND expires_at > ?",
                claims.tokenId(), user.id(), Instant.now().getEpochSecond());
        if (consumed != 1) {
            throw SessionTokens.expired();
        }
        return session(user, membership(user.id()));
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void logout(long userId) {
        jdbc.update("UPDATE `user` SET token_version = token_version + 1 WHERE id = ?", userId);
        jdbc.update("DELETE FROM refresh_session WHERE user_id = ?", userId);
    }

    Access access(String token, boolean familyRequired) {
        SessionTokens.Claims claims = tokens.read(token, "access");
        User user = verifiedUser(claims, false);
        Membership membership = membership(user.id());
        if (membership != null) {
            return new Access(new Actor(user.id(), membership.familyId(), membership.role()), false);
        }
        return new Access(new Actor(user.id(), null, null), familyRequired && wasDissolved(claims));
    }

    private boolean matches(String password, String hash) {
        if (hash.startsWith(LONG_HASH)) {
            return passwords.matches(digestPassword(password), hash.substring(LONG_HASH.length()));
        }
        return password.getBytes(StandardCharsets.UTF_8).length <= 72 && passwords.matches(password, hash);
    }

    private static String digestPassword(String password) {
        try {
            byte[] hash = MessageDigest.getInstance("SHA-256").digest(password.getBytes(StandardCharsets.UTF_8));
            return Base64.getEncoder().encodeToString(hash);
        } catch (NoSuchAlgorithmException exception) {
            throw new IllegalStateException("没有可用的 SHA-256", exception);
        }
    }

    private User verifiedUser(SessionTokens.Claims claims, boolean lock) {
        User user = findById(claims.userId(), lock);
        if (user == null) {
            throw SessionTokens.expired();
        }
        requireEnabled(user);
        if (claims.version() != user.version()) {
            throw SessionTokens.expired();
        }
        return user;
    }

    private static void requireEnabled(User user) {
        if (user.status() != 1) {
            throw Api.fail(403, 10004, "账号已停用");
        }
    }

    private User findUser(String account) {
        return first(jdbc.query(USER_SELECT + " WHERE account = ?", USERS, account));
    }

    private User findById(long userId, boolean lock) {
        return first(jdbc.query(USER_SELECT + " WHERE id = ?" + (lock ? " FOR UPDATE" : ""), USERS, userId));
    }

    private Membership membership(long userId) {
        return first(jdbc.query(ACTIVE_MEMBERSHIP, (row, number) -> new Membership(
                row.getLong("id"), row.getString("name"), row.getString("role")), userId));
    }

    private boolean wasDissolved(SessionTokens.Claims claims) {
        LocalDateTime dissolvedAt = first(jdbc.query(HISTORICAL_FAMILY,
                (result, number) -> result.getObject("dissolved_at", LocalDateTime.class), claims.userId()));
        return dissolvedAt != null && !claims.issuedAt().isAfter(dissolvedAt.atZone(Values.ZONE).toInstant());
    }

    private Map<String, Object> loginResult(User user, Membership membership) {
        Map<String, Object> result = session(user, membership);
        result.put("user", Api.fields("id", user.id(), "account", user.account(),
                "nickname", user.nickname(), "status", user.status(), "createdAt", format(user.createdAt())));
        result.put("family", membership == null ? null : Api.fields("id", membership.familyId(),
                "name", membership.familyName(), "myRole", membership.role()));
        return result;
    }

    private Map<String, Object> session(User user, Membership membership) {
        SessionTokens.Session session = tokens.issue(user.id(), user.version(), membership == null ? null : membership.familyId(),
                membership == null ? null : membership.role());
        jdbc.update("DELETE FROM refresh_session WHERE user_id = ? AND expires_at <= ?",
                user.id(), Instant.now().getEpochSecond());
        jdbc.update("INSERT INTO refresh_session (token_id, user_id, expires_at) VALUES (?, ?, ?)",
                session.refreshId(), user.id(), session.refreshExpiration());
        return session.payload();
    }

    static <T> T first(List<T> values) {
        return values.isEmpty() ? null : values.get(0);
    }

    static int length(String value) {
        return value.codePointCount(0, value.length());
    }

    static String format(LocalDateTime value) {
        return value == null ? null : DATE_TIME.format(value);
    }

    private static String normalizeAccount(String account) {
        return account == null ? null : account.strip().toLowerCase(Locale.ROOT);
    }

    private record User(long id, String account, String passwordHash, String nickname, int status,
                        long version, LocalDateTime createdAt) {}
    private record Membership(long familyId, String familyName, String role) {}
    record Access(Actor actor, boolean dissolved) {}
}
