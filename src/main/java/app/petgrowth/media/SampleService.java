package app.petgrowth.media;

import app.petgrowth.common.Actor;
import app.petgrowth.common.Api;
import app.petgrowth.common.Values;
import app.petgrowth.records.RecognizeSettings;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;

@Service
class SampleService {
    private static final Map<String, String> SAMPLE_SORTS = Map.of("createdAt", "s.created_at", "id", "s.id");
    private static final String SAMPLE_FROM = """
            FROM pet_sample s
            JOIN photo ph ON ph.id = s.photo_id AND ph.family_id = s.family_id
                         AND ph.pet_id = s.pet_id AND ph.is_deleted = 0
            """;
    private static final String SAMPLE_SELECT = """
            SELECT s.id, s.pet_id, s.photo_id, s.created_at, s.created_by, ph.thumb_path,
                   u.nickname, u.account
            """ + SAMPLE_FROM + " LEFT JOIN `user` u ON u.id = s.created_by";

    private final JdbcTemplate jdbc;
    private final PhotoService photos;
    private final MediaUrlSigner signer;
    private final RecognizeSettings recognize;

    SampleService(JdbcTemplate jdbc, PhotoService photos, MediaUrlSigner signer, RecognizeSettings recognize) {
        this.jdbc = jdbc;
        this.photos = photos;
        this.signer = signer;
        this.recognize = recognize;
    }

    Map<String, Object> list(Actor actor, long petId, Integer pageNumber, Integer pageSize, String sort) {
        long familyId = actor.requireFamily();
        photos.requirePet(familyId, petId);
        var page = Values.page(pageNumber, pageSize, sort, "createdAt,desc", SAMPLE_SORTS);
        String filter = " WHERE s.family_id = ? AND s.pet_id = ?";
        Long total = jdbc.queryForObject("SELECT COUNT(*) " + SAMPLE_FROM + filter, Long.class, familyId, petId);
        var rows = jdbc.query(SAMPLE_SELECT + filter + " ORDER BY " + page.orderBy() + " LIMIT ? OFFSET ?",
                (rs, row) -> sampleFields(actor, rs), familyId, petId, page.size(), page.offset());

        Map<String, Object> result = new LinkedHashMap<>(page.result(rows, total == null ? 0 : total));
        result.put("sampleMinCount", recognize.sampleMinCount());
        result.put("modelVersion", recognize.modelVersion());
        return result;
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public Map<String, Object> register(Actor actor, long petId, Map<String, Object> body) {
        long familyId = actor.requireFamily();
        photos.requirePet(familyId, petId);
        long photoId = Values.id(body, "photoId");
        PhotoService.LockedPhoto photo = photos.lockPhoto(familyId, photoId, false);
        if (photo.petId() != petId) {
            throw Api.fail(400, 10005, "只能使用该宠物的照片登记样本");
        }

        try {
            jdbc.update("""
                    INSERT INTO pet_sample (family_id, pet_id, photo_id, created_by, created_at)
                    VALUES (?, ?, ?, ?, ?)
                    """, familyId, petId, photoId, actor.userId(), Values.now());
        } catch (DuplicateKeyException ex) {
            throw Api.fail(409, 50002, "这张照片已经登记为参考样本");
        }
        return jdbc.queryForObject(SAMPLE_SELECT + " WHERE s.family_id = ? AND s.pet_id = ? AND s.photo_id = ?",
                (rs, row) -> sampleFields(actor, rs), familyId, petId, photoId);
    }

    @Transactional
    public void remove(Actor actor, long sampleId) {
        long familyId = actor.requireFamily();
        Long photoId = jdbc.query("""
                SELECT s.photo_id
                FROM pet_sample s
                JOIN photo ph ON ph.id = s.photo_id AND ph.family_id = s.family_id
                WHERE s.family_id = ? AND s.id = ?
                """, (rs, row) -> rs.getLong("photo_id"), familyId, sampleId).stream().findFirst().orElse(null);
        if (photoId == null) {
            return;
        }

        photos.lockPhoto(familyId, photoId, true);
        Long creator = jdbc.query("SELECT created_by FROM pet_sample WHERE family_id = ? AND id = ? FOR UPDATE",
                (rs, row) -> rs.getLong("created_by"), familyId, sampleId).stream().findFirst().orElse(null);
        if (creator == null) {
            return;
        }
        if (!actor.canManage(creator)) {
            throw Api.fail(403, 40300, "仅样本登记者或管理员可移除");
        }
        jdbc.update("DELETE FROM pet_sample WHERE family_id = ? AND id = ?", familyId, sampleId);
    }

    private Map<String, Object> sampleFields(Actor actor, ResultSet rs) throws SQLException {
        long photoId = rs.getLong("photo_id");
        Map<String, Object> sample = new LinkedHashMap<>(Api.fields(
                "id", rs.getLong("id"),
                "petId", rs.getLong("pet_id"),
                "photoId", photoId,
                "url", signer.url(photoId, actor.userId(), "original"),
                "createdAt", Values.dateTime(rs.getTimestamp("created_at")),
                "createdBy", rs.getLong("created_by"),
                "createdByName", Values.displayName(rs.getString("nickname"), rs.getString("account"))
        ));
        if (rs.getString("thumb_path") != null) {
            sample.put("thumbUrl", signer.url(photoId, actor.userId(), "thumb"));
        }
        return sample;
    }
}
