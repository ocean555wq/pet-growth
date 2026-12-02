package app.petgrowth.account;

import app.petgrowth.common.Api;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.time.Instant;
import java.util.Base64;
import java.util.HexFormat;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;

@Component
class SessionTokens {
    static final long ACCESS_SECONDS = 1_800;
    private static final long REFRESH_SECONDS = 604_800;
    private static final String ISSUER = "pet-growth";
    private static final String ALGORITHM = "HmacSHA256";
    private static final Base64.Encoder ENCODER = Base64.getUrlEncoder().withoutPadding();
    private static final Base64.Decoder DECODER = Base64.getUrlDecoder();
    private static final String HEADER = ENCODER.encodeToString(
            "{\"alg\":\"HS256\",\"typ\":\"JWT\"}".getBytes(StandardCharsets.UTF_8));

    private final ObjectMapper json;
    private final SecretKeySpec signingKey;

    SessionTokens(ObjectMapper json, @Value("${app.security.jwt-secret}") String secret) {
        byte[] key = secret.getBytes(StandardCharsets.UTF_8);
        if (key.length < 32) {
            throw new IllegalArgumentException("JWT_SECRET 必须至少为 32 字节");
        }
        this.json = json;
        this.signingKey = new SecretKeySpec(key, ALGORITHM);
    }

    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    Session issue(long userId, long version, Long familyId, String role) {
        Instant now = Instant.now();
        String refreshId = UUID.randomUUID().toString();
        long refreshExpiration = now.getEpochSecond() + REFRESH_SECONDS;
        Map<String, Object> payload = Api.fields(
                "accessToken", issue(userId, version, familyId, role, "access", now,
                        now.getEpochSecond() + ACCESS_SECONDS, UUID.randomUUID().toString()),
                "refreshToken", issue(userId, version, familyId, role, "refresh", now, refreshExpiration, refreshId),
                "tokenType", "Bearer",
                "expiresIn", ACCESS_SECONDS);
        return new Session(payload, refreshId, refreshExpiration);
    }

    Claims read(String token, String kind) {
        if (token == null || token.length() > 4096) {
            throw expired();
        }
        try {
            String[] parts = token.split("\\.", -1);
            if (parts.length != 3 || !HEADER.equals(parts[0])) {
                throw expired();
            }
            byte[] expected = sign(parts[0] + "." + parts[1]);
            byte[] actual = DECODER.decode(parts[2]);
            if (!MessageDigest.isEqual(expected, actual)) {
                throw expired();
            }
            JsonNode body = json.readTree(DECODER.decode(parts[1]));
            long now = Instant.now().getEpochSecond();
            if (body == null || !ISSUER.equals(body.path("iss").asText())
                    || !kind.equals(body.path("kind").asText())
                    || !body.path("exp").isIntegralNumber() || body.path("exp").asLong() <= now
                    || !body.path("iat").isIntegralNumber() || body.path("iat").asLong() > now + 30
                    || !body.path("iatMs").isIntegralNumber()
                    || Math.floorDiv(body.path("iatMs").asLong(), 1000) != body.path("iat").asLong()
                    || !body.path("tv").isIntegralNumber() || body.path("tv").asLong() < 0) {
                throw expired();
            }
            long userId = Long.parseLong(body.path("sub").asText());
            Long familyId = body.has("fid") ? body.path("fid").asLong() : null;
            if (userId <= 0 || (familyId != null && familyId <= 0)) {
                throw expired();
            }
            UUID tokenId = UUID.fromString(body.path("jti").asText());
            return new Claims(userId, body.path("tv").asLong(),
                    Instant.ofEpochMilli(body.path("iatMs").asLong()), tokenId.toString());
        } catch (IllegalArgumentException | IOException exception) {
            throw expired();
        }
    }

    String inviteHash(String code) {
        return HexFormat.of().formatHex(sign("invite:" + code));
    }

    private String issue(long userId, long version, Long familyId, String role,
                         String kind, Instant now, long expiration, String tokenId) {
        Map<String, Object> claims = new LinkedHashMap<>();
        claims.put("sub", Long.toString(userId));
        if (familyId != null) {
            claims.put("fid", familyId);
            claims.put("role", role);
        }
        claims.put("tv", version);
        claims.put("iss", ISSUER);
        claims.put("iat", now.getEpochSecond());
        claims.put("iatMs", now.toEpochMilli());
        claims.put("exp", expiration);
        claims.put("jti", tokenId);
        claims.put("kind", kind);
        try {
            String content = HEADER + "." + ENCODER.encodeToString(json.writeValueAsBytes(claims));
            return content + "." + ENCODER.encodeToString(sign(content));
        } catch (IOException exception) {
            throw new IllegalStateException("无法签发令牌", exception);
        }
    }

    private byte[] sign(String content) {
        try {
            Mac mac = Mac.getInstance(ALGORITHM);
            mac.init(signingKey);
            return mac.doFinal(content.getBytes(StandardCharsets.UTF_8));
        } catch (GeneralSecurityException exception) {
            throw new IllegalStateException("无法使用 HS256 签名", exception);
        }
    }

    static RuntimeException expired() {
        return Api.fail(401, 10003, "登录状态失效，请重新登录");
    }

    record Claims(long userId, long version, Instant issuedAt, String tokenId) {}
    record Session(Map<String, Object> payload, String refreshId, long refreshExpiration) {}
}
