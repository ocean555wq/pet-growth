package app.petgrowth.account;

import app.petgrowth.common.Actor;
import app.petgrowth.common.Api;
import app.petgrowth.common.Values;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import static app.petgrowth.account.AccountService.first;
import static app.petgrowth.account.AccountService.format;

@Service
class FamilyService {
    private static final String ADMIN = "ADMIN";
    private static final String MEMBER = "MEMBER";
    private static final String INVITE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private static final int INVITE_USES = 5;
    private static final String FAMILY_SELECT = """
            SELECT id, name, status, invite_code_hash, invite_expires_at, invite_remaining_uses,
                   dissolved_at, created_at FROM family
            """;
    private static final RowMapper<FamilyRow> FAMILIES = (row, number) -> new FamilyRow(
            row.getLong("id"), row.getString("name"), row.getInt("status"), row.getString("invite_code_hash"),
            row.getObject("invite_expires_at", LocalDateTime.class),
            row.getObject("invite_remaining_uses", Integer.class),
            row.getObject("dissolved_at", LocalDateTime.class), row.getObject("created_at", LocalDateTime.class));

    private final JdbcTemplate jdbc;
    private final SessionTokens tokens;
    private final SecureRandom random = new SecureRandom();

    FamilyService(JdbcTemplate jdbc, SessionTokens tokens) {
        this.jdbc = jdbc;
        this.tokens = tokens;
    }

    @Transactional(readOnly = true)
    public Map<String, Object> current(Actor actor) {
        FamilyRow family = enabledFamily(actor.requireFamily(), false);
        List<Map<String, Object>> members = jdbc.query("""
                SELECT m.user_id, m.role, m.created_at, u.account, u.nickname
                  FROM family_member m JOIN `user` u ON u.id = m.user_id
                 WHERE m.family_id = ? AND m.is_deleted = 0
                 ORDER BY m.id
                """, (row, number) -> Api.fields(
                "userId", row.getLong("user_id"), "account", row.getString("account"),
                "displayName", Values.displayName(row.getString("nickname"), row.getString("account")),
                "role", row.getString("role"), "joinedAt", format(row.getObject("created_at", LocalDateTime.class)),
                "isMe", row.getLong("user_id") == actor.userId()), family.id());
        Map<String, Object> me = members.stream().filter(member -> Boolean.TRUE.equals(member.get("isMe")))
                .findFirst().orElseThrow(FamilyService::noFamily);
        return Api.fields("family", payload(family), "myRole", me.get("role"),
                "myUserId", actor.userId(), "members", members);
    }

    @Transactional
    public Map<String, Object> create(Actor actor, String name) {
        String cleaned = name == null ? "" : name.strip();
        if (cleaned.isEmpty() || AccountService.length(cleaned) > 64) {
            throw Api.fail(400, 10005, "家庭名称须为 1–64 字");
        }
        requireUnaffiliated(actor.userId());
        GeneratedKeyHolder key = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            var insert = connection.prepareStatement("INSERT INTO family (name) VALUES (?)", new String[]{"id"});
            insert.setString(1, cleaned);
            return insert;
        }, key);
        Number familyId = key.getKey();
        if (familyId == null) {
            throw new IllegalStateException("数据库未返回新家庭的 ID");
        }
        insertMember(familyId.longValue(), actor.userId(), ADMIN);
        Map<String, Object> result = payload(enabledFamily(familyId.longValue(), false));
        result.put("myRole", ADMIN);
        return result;
    }

    @Transactional
    public Map<String, Object> join(Actor actor, String inviteCode) {
        requireUnaffiliated(actor.userId());
        String code = inviteCode == null ? "" : inviteCode.strip().toUpperCase(Locale.ROOT);
        if (!code.matches("[A-Z0-9]{6}")) {
            throw invalidInvite();
        }
        FamilyRow family = first(jdbc.query(FAMILY_SELECT + " WHERE invite_code_hash = ? FOR UPDATE",
                FAMILIES, tokens.inviteHash(code)));
        if (family == null || family.status() != 1 || family.inviteExpiresAt() == null
                || !family.inviteExpiresAt().isAfter(LocalDateTime.now(Values.ZONE))
                || family.inviteRemainingUses() == null || family.inviteRemainingUses() <= 0) {
            throw invalidInvite();
        }
        insertMember(family.id(), actor.userId(), MEMBER);
        jdbc.update("UPDATE family SET invite_remaining_uses = invite_remaining_uses - 1 WHERE id = ?", family.id());
        Map<String, Object> joined = payload(family);
        joined.put("inviteRemainingUses", family.inviteRemainingUses() - 1);
        return Api.fields("family", joined, "myRole", MEMBER, "myUserId", actor.userId());
    }

    @Transactional
    public Map<String, Object> regenerateInvite(Actor actor) {
        FamilyRow family = lockFor(actor, true);
        LocalDateTime expiry = LocalDateTime.now(Values.ZONE).plusDays(7);
        for (int attempt = 0; attempt < 8; attempt++) {
            String code = inviteCode();
            String hash = tokens.inviteHash(code);
            if (hash.equals(family.inviteCodeHash())) {
                continue;
            }
            try {
                jdbc.update("""
                        UPDATE family SET invite_code_hash = ?, invite_expires_at = ?, invite_remaining_uses = ?
                         WHERE id = ?
                        """, hash, expiry, INVITE_USES, family.id());
                return Api.fields("inviteCode", code, "expiresAt", format(expiry), "remainingUses", INVITE_USES);
            } catch (DuplicateKeyException collision) {
                // Another family received the same code. Draw a fresh one before returning it.
            }
        }
        throw new IllegalStateException("无法生成唯一邀请码");
    }

    @Transactional
    public void remove(Actor actor, long userId) {
        FamilyRow family = lockFor(actor, true);
        MemberRow target = member(family.id(), userId, true);
        if (target == null) {
            if (member(family.id(), userId, false) != null) {
                return;
            }
            throw missingMember();
        }
        if (userId == actor.userId() || isLastAdmin(family.id(), target.role())) {
            throw lastAdmin();
        }
        endMembership(target.id(), LocalDateTime.now(Values.ZONE));
    }

    @Transactional
    public Map<String, Object> transfer(Actor actor, long userId) {
        FamilyRow family = lockFor(actor, true);
        MemberRow target = member(family.id(), userId, true);
        if (target == null) {
            throw missingMember();
        }
        if (ADMIN.equals(target.role())) {
            throw Api.fail(409, 20006, "目标成员已是管理员");
        }
        jdbc.update("""
                UPDATE family_member SET role = CASE WHEN user_id = ? THEN 'ADMIN' ELSE 'MEMBER' END
                 WHERE family_id = ? AND is_deleted = 0 AND user_id IN (?, ?)
                """, userId, family.id(), userId, actor.userId());
        return Api.fields("oldRole", MEMBER, "newRole", ADMIN);
    }

    @Transactional
    public void leave(Actor actor) {
        FamilyRow family = lockFor(actor, false);
        MemberRow current = member(family.id(), actor.userId(), true);
        if (isLastAdmin(family.id(), current.role())) {
            throw lastAdmin();
        }
        endMembership(current.id(), LocalDateTime.now(Values.ZONE));
    }

    @Transactional
    public void dissolve(Actor actor, String confirmation) {
        FamilyRow family = lockFor(actor, true);
        if (confirmation == null || !family.name().equals(confirmation.strip())) {
            throw Api.fail(422, 20005, "家庭名称不匹配");
        }
        LocalDateTime now = LocalDateTime.now(Values.ZONE);
        jdbc.update("UPDATE family SET status = 0, dissolved_at = ? WHERE id = ?", now, family.id());
        jdbc.update("UPDATE family_member SET is_deleted = 1, deleted_at = ? WHERE family_id = ? AND is_deleted = 0",
                now, family.id());
    }

    private void requireUnaffiliated(long userId) {
        jdbc.queryForObject("SELECT id FROM `user` WHERE id = ? FOR UPDATE", Long.class, userId);
        long memberships = jdbc.queryForObject("SELECT COUNT(*) FROM family_member WHERE active_user_id = ?",
                Long.class, userId);
        if (memberships > 0) {
            throw alreadyMember();
        }
    }

    private void insertMember(long familyId, long userId, String role) {
        try {
            jdbc.update("INSERT INTO family_member (family_id, user_id, role) VALUES (?, ?, ?)",
                    familyId, userId, role);
        } catch (DuplicateKeyException exception) {
            throw alreadyMember();
        }
    }

    private FamilyRow lockFor(Actor actor, boolean adminRequired) {
        FamilyRow family = enabledFamily(actor.requireFamily(), true);
        MemberRow current = member(family.id(), actor.userId(), true);
        if (current == null) {
            throw noFamily();
        }
        if (adminRequired && !ADMIN.equals(current.role())) {
            throw Api.fail(403, 40300, "无操作权限");
        }
        return family;
    }

    private FamilyRow enabledFamily(long id, boolean lock) {
        FamilyRow family = first(jdbc.query(FAMILY_SELECT + " WHERE id = ?" + (lock ? " FOR UPDATE" : ""),
                FAMILIES, id));
        if (family == null) {
            throw noFamily();
        }
        if (family.status() != 1) {
            throw Api.fail(403, 20007, "家庭已解散");
        }
        return family;
    }

    private MemberRow member(long familyId, long userId, boolean active) {
        String sql = "SELECT id, role FROM family_member WHERE family_id = ? AND user_id = ?"
                + (active ? " AND is_deleted = 0" : "") + " ORDER BY id DESC LIMIT 1";
        return first(jdbc.query(sql, (row, number) -> new MemberRow(row.getLong("id"), row.getString("role")),
                familyId, userId));
    }

    private boolean isLastAdmin(long familyId, String role) {
        return ADMIN.equals(role) && jdbc.queryForObject("""
                SELECT COUNT(*) FROM family_member WHERE family_id = ? AND is_deleted = 0 AND role = 'ADMIN'
                """, Long.class, familyId) <= 1;
    }

    private void endMembership(long membershipId, LocalDateTime when) {
        jdbc.update("UPDATE family_member SET is_deleted = 1, deleted_at = ? WHERE id = ?", when, membershipId);
    }

    private String inviteCode() {
        StringBuilder code = new StringBuilder(6);
        for (int index = 0; index < 6; index++) {
            code.append(INVITE_ALPHABET.charAt(random.nextInt(INVITE_ALPHABET.length())));
        }
        return code.toString();
    }

    private static Map<String, Object> payload(FamilyRow row) {
        Map<String, Object> result = Api.fields("id", row.id(), "name", row.name(), "status", row.status(),
                "createdAt", format(row.createdAt()));
        if (row.inviteExpiresAt() != null) {
            result.put("inviteExpiresAt", format(row.inviteExpiresAt()));
        }
        if (row.inviteRemainingUses() != null) {
            result.put("inviteRemainingUses", row.inviteRemainingUses());
        }
        if (row.dissolvedAt() != null) {
            result.put("dissolvedAt", format(row.dissolvedAt()));
        }
        return result;
    }

    private static RuntimeException noFamily() {
        return Api.fail(404, 20008, "当前用户无家庭");
    }

    private static RuntimeException missingMember() {
        return Api.fail(404, 20003, "成员不存在或不属于本家庭");
    }

    private static RuntimeException alreadyMember() {
        return Api.fail(409, 20001, "当前用户已有家庭");
    }

    private static RuntimeException invalidInvite() {
        return Api.fail(422, 20002, "邀请码无效、已过期或次数用尽");
    }

    private static RuntimeException lastAdmin() {
        return Api.fail(409, 20004, "唯一管理员不可移除或退出");
    }

    private record FamilyRow(long id, String name, int status, String inviteCodeHash, LocalDateTime inviteExpiresAt,
                             Integer inviteRemainingUses, LocalDateTime dissolvedAt, LocalDateTime createdAt) {}
    private record MemberRow(long id, String role) {}
}
