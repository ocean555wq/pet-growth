package app.petgrowth.media;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.time.Instant;
import java.util.Base64;

@Component
class MediaUrlSigner {
    private static final long VALIDITY_SECONDS = 15 * 60;

    private final SecretKeySpec key;
    private final String publicBase;

    MediaUrlSigner(@Value("${app.security.jwt-secret}") String secret,
                   @Value("${app.media.public-base:}") String publicBase) {
        this.key = new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256");
        this.publicBase = publicBase.strip().replaceFirst("/+$", "");
    }

    String url(long photoId, long viewerId, String variant) {
        long now = Instant.now().getEpochSecond();
        long expires = (now / 60) * 60 + VALIDITY_SECONDS;
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(signature(photoId, viewerId, variant, expires));
        String base = publicBase.isEmpty() ? ServletUriComponentsBuilder.fromCurrentContextPath().build().toUriString() : publicBase;
        return base + "/media/photos/" + photoId + "/" + variant
                + "?viewerId=" + viewerId + "&expires=" + expires + "&sig=" + token;
    }

    boolean isValid(long photoId, long viewerId, String variant, long expires, String token) {
        long now = Instant.now().getEpochSecond();
        if (expires <= now || expires > now + VALIDITY_SECONDS || token == null || token.length() != 43) {
            return false;
        }
        try {
            byte[] actual = Base64.getUrlDecoder().decode(token);
            return MessageDigest.isEqual(signature(photoId, viewerId, variant, expires), actual);
        } catch (IllegalArgumentException ex) {
            return false;
        }
    }

    private byte[] signature(long photoId, long viewerId, String variant, long expires) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(key);
            String payload = "pet-growth/photo/v1\n" + photoId + "\n" + viewerId + "\n" + variant + "\n" + expires;
            return mac.doFinal(payload.getBytes(StandardCharsets.UTF_8));
        } catch (GeneralSecurityException ex) {
            throw new IllegalStateException("Unable to sign photo URL", ex);
        }
    }
}
