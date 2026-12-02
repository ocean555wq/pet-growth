package app.petgrowth.media;

import app.petgrowth.common.Api;
import org.springframework.core.io.Resource;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
class MediaController {
    private final JdbcTemplate jdbc;
    private final MediaFiles files;
    private final MediaUrlSigner signer;

    MediaController(JdbcTemplate jdbc, MediaFiles files, MediaUrlSigner signer) {
        this.jdbc = jdbc;
        this.files = files;
        this.signer = signer;
    }

    @GetMapping("/media/photos/{photoId}/{variant:original|thumb}")
    ResponseEntity<Resource> download(@PathVariable long photoId, @PathVariable String variant,
                                      @RequestParam long viewerId, @RequestParam long expires,
                                      @RequestParam(name = "sig") String token) {
        if (!signer.isValid(photoId, viewerId, variant, expires, token)) {
            throw Api.fail(404, 50001, "照片链接无效或已过期");
        }

        boolean thumb = variant.equals("thumb");
        PhotoFile result = jdbc.query("""
                SELECT ph.storage_path, ph.thumb_path, ph.mime_type
                FROM photo ph
                JOIN family f ON f.id = ph.family_id AND f.status = 1
                JOIN family_member fm ON fm.family_id = ph.family_id AND fm.is_deleted = 0
                JOIN `user` u ON u.id = fm.user_id AND u.status = 1
                WHERE ph.id = ? AND ph.is_deleted = 0 AND fm.user_id = ?
                """,
                (rs, index) -> new PhotoFile(
                        rs.getString(thumb ? "thumb_path" : "storage_path"),
                        thumb ? "image/png" : rs.getString("mime_type")),
                photoId, viewerId).stream().findFirst().orElse(null);

        if (result == null || result.path() == null) {
            throw Api.fail(404, 50001, "照片不存在");
        }
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(result.mime()))
                .cacheControl(CacheControl.noStore())
                .header("X-Content-Type-Options", "nosniff")
                .body(files.load(result.path()));
    }

    private record PhotoFile(String path, String mime) {}
}
