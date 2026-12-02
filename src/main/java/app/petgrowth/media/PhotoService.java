package app.petgrowth.media;

import app.petgrowth.common.Actor;
import app.petgrowth.common.Api;
import app.petgrowth.common.Values;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.multipart.MultipartFile;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Objects;
import java.util.concurrent.atomic.AtomicBoolean;

@Service
class PhotoService {
    private static final Map<String, String> PHOTO_SORTS = Map.of(
            "shotDate", "ph.shot_date", "createdAt", "ph.created_at", "id", "ph.id"
    );
    private static final String PHOTO_SELECT = """
            SELECT ph.*, p.name AS pet_name, u.nickname, u.account,
                   EXISTS(SELECT 1 FROM pet_sample s
                          WHERE s.family_id = ph.family_id AND s.photo_id = ph.id) AS is_sample,
                   EXISTS(SELECT 1 FROM family_member fm
                          WHERE fm.family_id = ph.family_id AND fm.user_id = ph.created_by
                            AND fm.is_deleted = 0) AS creator_active
            FROM photo ph
            JOIN pet p ON p.id = ph.pet_id AND p.family_id = ph.family_id
            LEFT JOIN `user` u ON u.id = ph.created_by
            """;

    private final JdbcTemplate jdbc;
    private final MediaFiles files;
    private final MediaUrlSigner signer;

    PhotoService(JdbcTemplate jdbc, MediaFiles files, MediaUrlSigner signer) {
        this.jdbc = jdbc;
        this.files = files;
        this.signer = signer;
    }

    Map<String, Object> list(Actor actor, long petId, Integer pageNumber, Integer pageSize, String sort) {
        long familyId = actor.requireFamily();
        requirePet(familyId, petId);
        var page = Values.page(pageNumber, pageSize, sort, "shotDate,desc", PHOTO_SORTS);
        String filter = " WHERE ph.family_id = ? AND ph.pet_id = ? AND ph.is_deleted = 0";
        Long total = jdbc.queryForObject("SELECT COUNT(*) FROM photo ph" + filter, Long.class, familyId, petId);
        var photos = jdbc.query(PHOTO_SELECT + filter + " ORDER BY " + page.orderBy() + " LIMIT ? OFFSET ?",
                (rs, row) -> photoFields(actor, rs), familyId, petId, page.size(), page.offset());
        return page.result(photos, total == null ? 0 : total);
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public Upload upload(Actor actor, MultipartFile file, String pet, String shotDate, String description,
                         String requestId) {
        long familyId = actor.requireFamily();
        String idempotencyKey = Values.text(Api.fields("clientRequestId", requestId), "clientRequestId", 1, 64);
        var previous = byRequest(actor, familyId, idempotencyKey);
        if (previous != null) {
            return new Upload(previous, false);
        }

        long petId = formPetId(pet);
        requirePet(familyId, petId);
        LocalDate date = shotDate == null ? Values.now().toLocalDateTime().toLocalDate()
                : requiredDate(shotDate);
        String caption = description(Api.fields("description", description));
        MediaFiles.Stored stored = files.store(familyId, file);
        AtomicBoolean inserted = new AtomicBoolean(false);
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCompletion(int status) {
                if (status != STATUS_COMMITTED || !inserted.get()) {
                    files.discard(stored);
                }
            }
        });

        try {
            var now = Values.now();
            jdbc.update("""
                    INSERT INTO photo (family_id, pet_id, created_by, storage_path, thumb_path, shot_date,
                                       description, mime_type, size_bytes, width, height, client_request_id,
                                       created_at, updated_at)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """, familyId, petId, actor.userId(), stored.original(), stored.thumbnail(), date,
                    caption, stored.mime(), stored.size(), stored.width(), stored.height(), idempotencyKey, now, now);
        } catch (DuplicateKeyException conflict) {
            var raced = byRequest(actor, familyId, idempotencyKey);
            if (raced == null) {
                throw conflict;
            }
            return new Upload(raced, false);
        }
        inserted.set(true);
        return new Upload(Objects.requireNonNull(byRequest(actor, familyId, idempotencyKey)), true);
    }

    Map<String, Object> detail(Actor actor, long photoId) {
        long familyId = actor.requireFamily();
        return jdbc.query(PHOTO_SELECT + " WHERE ph.family_id = ? AND ph.id = ? AND ph.is_deleted = 0",
                (rs, row) -> photoFields(actor, rs), familyId, photoId).stream().findFirst()
                .orElseThrow(() -> Api.fail(404, 50001, "照片不存在"));
    }

    @Transactional
    public Map<String, Object> edit(Actor actor, long photoId, Map<String, Object> body) {
        long familyId = actor.requireFamily();
        LockedPhoto photo = lockPhoto(familyId, photoId, false);
        requireOwner(actor, photo.creator());

        long petId = photo.petId();
        if (body.containsKey("petId")) {
            petId = Values.id(body, "petId");
            requirePet(familyId, petId);
            if (petId != photo.petId()) {
                requireUnlinked(familyId, photoId);
            }
        }
        LocalDate date = body.containsKey("shotDate") ? requiredDate(body.get("shotDate")) : photo.shotDate();
        String caption = body.containsKey("description") ? description(body) : photo.description();

        jdbc.update("""
                UPDATE photo SET pet_id = ?, shot_date = ?, description = ?, updated_at = ?
                WHERE family_id = ? AND id = ? AND is_deleted = 0
                """, petId, date, caption, Values.now(), familyId, photoId);
        return detail(actor, photoId);
    }

    @Transactional
    public void delete(Actor actor, long photoId) {
        long familyId = actor.requireFamily();
        LockedPhoto photo = lockPhoto(familyId, photoId, true);
        requireOwner(actor, photo.creator());
        if (!photo.deleted()) {
            requireUnlinked(familyId, photoId);
            var now = Values.now();
            jdbc.update("""
                    UPDATE photo SET is_deleted = 1, deleted_at = ?, updated_at = ?
                    WHERE family_id = ? AND id = ?
                    """, now, now, familyId, photoId);
        }
    }

    void requirePet(long familyId, long petId) {
        Long total = jdbc.queryForObject("SELECT COUNT(*) FROM pet WHERE family_id = ? AND id = ?",
                Long.class, familyId, petId);
        if (total == null || total == 0) {
            throw Api.fail(404, 30001, "宠物不存在");
        }
    }

    LockedPhoto lockPhoto(long familyId, long photoId, boolean includeDeleted) {
        return jdbc.query("""
                SELECT pet_id, created_by, shot_date, description, is_deleted
                FROM photo WHERE family_id = ? AND id = ? FOR UPDATE
                """,
                (rs, row) -> new LockedPhoto(rs.getLong("pet_id"), rs.getLong("created_by"),
                        rs.getObject("shot_date", LocalDate.class), rs.getString("description"),
                        rs.getBoolean("is_deleted")),
                familyId, photoId).stream().findFirst().filter(photo -> includeDeleted || !photo.deleted())
                .orElseThrow(() -> Api.fail(404, 50001, "照片不存在"));
    }

    private void requireUnlinked(long familyId, long photoId) {
        Long linked = jdbc.queryForObject("SELECT COUNT(*) FROM pet_sample WHERE family_id = ? AND photo_id = ?",
                Long.class, familyId, photoId);
        if (linked != null && linked > 0) {
            throw Api.fail(409, 50003, "照片已登记为参考样本，请先解除关联");
        }
    }

    private static void requireOwner(Actor actor, long creator) {
        if (!actor.canManage(creator)) {
            throw Api.fail(403, 40300, "仅照片创建者或管理员可操作");
        }
    }

    private Map<String, Object> byRequest(Actor actor, long familyId, String requestId) {
        return jdbc.query(PHOTO_SELECT + " WHERE ph.family_id = ? AND ph.client_request_id = ?",
                (rs, row) -> photoFields(actor, rs), familyId, requestId).stream().findFirst().orElse(null);
    }

    private Map<String, Object> photoFields(Actor actor, ResultSet rs) throws SQLException {
        long id = rs.getLong("id");
        boolean active = rs.getBoolean("creator_active");
        Map<String, Object> data = new LinkedHashMap<>(Api.fields(
                "id", id,
                "petId", rs.getLong("pet_id"),
                "petName", rs.getString("pet_name"),
                "url", signer.url(id, actor.userId(), "original"),
                "thumbUrl", rs.getString("thumb_path") == null ? null : signer.url(id, actor.userId(), "thumb"),
                "shotDate", rs.getObject("shot_date", LocalDate.class).toString(),
                "description", rs.getString("description"),
                "mimeType", rs.getString("mime_type"),
                "sizeBytes", rs.getLong("size_bytes"),
                "width", rs.getObject("width", Integer.class),
                "height", rs.getObject("height", Integer.class),
                "isSample", rs.getBoolean("is_sample"),
                "createdBy", rs.getLong("created_by"),
                "createdByName", active ? Values.displayName(rs.getString("nickname"), rs.getString("account")) : "已移出成员",
                "createdByActive", active,
                "createdAt", Values.dateTime(rs.getTimestamp("created_at"))
        ));
        data.values().removeIf(Objects::isNull);
        return data;
    }

    private static long formPetId(String raw) {
        try {
            long value = Long.parseLong(raw);
            if (value > 0) {
                return value;
            }
        } catch (NumberFormatException ignored) {
            // Invalid IDs use the shared request validation error.
        }
        throw Api.fail(400, 10005, "petId 必须是正整数");
    }

    private static LocalDate requiredDate(Object raw) {
        LocalDate date = Values.date(raw, "shotDate");
        if (date == null) {
            throw Api.fail(400, 10005, "shotDate 不能为空");
        }
        return date;
    }

    private static String description(Map<String, Object> body) {
        String caption = Values.optional(body, "description", 300);
        return caption == null || caption.isBlank() ? null : caption.strip();
    }

    record Upload(Map<String, Object> photo, boolean created) {}

    record LockedPhoto(long petId, long creator, LocalDate shotDate, String description, boolean deleted) {}
}
