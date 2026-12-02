package app.petgrowth.records;

import app.petgrowth.common.Actor;
import app.petgrowth.common.Api;
import app.petgrowth.common.Values;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Map;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class DiaryService {
    private static final String DIARY_SELECT = """
            SELECT d.id, d.pet_id, d.content, d.created_by, d.created_at, d.updated_at,
                   u.account, u.nickname,
                   EXISTS (SELECT 1 FROM family_member m
                            WHERE m.family_id = d.family_id AND m.user_id = d.created_by AND m.is_deleted = 0)
                     AS creator_active
              FROM diary d LEFT JOIN `user` u ON u.id = d.created_by
             WHERE d.family_id = ? AND d.is_deleted = 0
            """;
    private static final Map<String, String> SORT_COLUMNS = Map.of(
            "createdAt", "d.created_at", "updatedAt", "d.updated_at", "id", "d.id");

    private final JdbcTemplate jdbc;
    private final PetService pets;

    public DiaryService(JdbcTemplate jdbc, PetService pets) {
        this.jdbc = jdbc;
        this.pets = pets;
    }

    @Transactional(readOnly = true)
    public Map<String, Object> list(long familyId, long petId, Integer pageNumber, Integer pageSize, String sort) {
        pets.requirePet(familyId, petId);
        var page = Values.page(pageNumber, pageSize, sort, "createdAt,desc", SORT_COLUMNS);
        long count = jdbc.queryForObject(
                "SELECT COUNT(*) FROM diary WHERE family_id = ? AND pet_id = ? AND is_deleted = 0",
                Long.class, familyId, petId);
        var entries = jdbc.query(DIARY_SELECT + " AND d.pet_id = ? ORDER BY " + page.orderBy() + " LIMIT ? OFFSET ?",
                this::toPayload, familyId, petId, page.size(), page.offset());
        return page.result(entries, count);
    }

    @Transactional
    public Map<String, Object> create(Actor actor, Map<String, Object> body) {
        long familyId = actor.requireFamily();
        long petId = Values.id(body, "petId");
        String content = Values.text(body, "content", 1, 2000);
        pets.requirePet(familyId, petId);
        var now = Values.now();
        var keys = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            var statement = connection.prepareStatement("""
                    INSERT INTO diary (family_id, pet_id, created_by, content, created_at, updated_at)
                    VALUES (?, ?, ?, ?, ?, ?)
                    """, Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, familyId);
            statement.setLong(2, petId);
            statement.setLong(3, actor.userId());
            statement.setString(4, content);
            statement.setTimestamp(5, now);
            statement.setTimestamp(6, now);
            return statement;
        }, keys);
        return detail(familyId, keys.getKey().longValue());
    }

    public Map<String, Object> detail(long familyId, long diaryId) {
        var entries = jdbc.query(DIARY_SELECT + " AND d.id = ?", this::toPayload, familyId, diaryId);
        if (entries.isEmpty()) {
            throw Api.fail(404, 50004, "日记不存在");
        }
        return entries.get(0);
    }

    @Transactional
    public Map<String, Object> edit(Actor actor, long diaryId, Map<String, Object> body) {
        long familyId = actor.requireFamily();
        DiaryIdentity entry = lockDiary(familyId, diaryId);
        if (entry.deleted()) {
            throw Api.fail(404, 50004, "日记不存在");
        }
        requireManager(actor, entry.creatorId());
        String content = Values.text(body, "content", 1, 2000);
        jdbc.update("UPDATE diary SET content = ?, updated_at = ? WHERE family_id = ? AND id = ?",
                content, Values.now(), familyId, diaryId);
        return detail(familyId, diaryId);
    }

    @Transactional
    public void delete(Actor actor, long diaryId) {
        long familyId = actor.requireFamily();
        DiaryIdentity entry = lockDiary(familyId, diaryId);
        if (entry.deleted() && !actor.canManage(entry.creatorId())) {
            throw Api.fail(404, 50004, "日记不存在");
        }
        requireManager(actor, entry.creatorId());
        if (!entry.deleted()) {
            var now = Values.now();
            jdbc.update("UPDATE diary SET is_deleted = 1, deleted_at = ?, updated_at = ? WHERE family_id = ? AND id = ?",
                    now, now, familyId, diaryId);
        }
    }

    private DiaryIdentity lockDiary(long familyId, long diaryId) {
        var entries = jdbc.query(
                "SELECT created_by, is_deleted FROM diary WHERE family_id = ? AND id = ? FOR UPDATE",
                (row, index) -> new DiaryIdentity(row.getLong("created_by"), row.getBoolean("is_deleted")),
                familyId, diaryId);
        if (entries.isEmpty()) {
            throw Api.fail(404, 50004, "日记不存在");
        }
        return entries.get(0);
    }

    private void requireManager(Actor actor, long creatorId) {
        if (!actor.canManage(creatorId)) {
            throw Api.fail(403, 40300, "无操作权限");
        }
    }

    private Map<String, Object> toPayload(ResultSet row, int index) throws SQLException {
        String account = row.getString("account");
        String name = account == null ? "已移出成员" : Values.displayName(row.getString("nickname"), account);
        return Api.fields("id", row.getLong("id"), "petId", row.getLong("pet_id"),
                "content", row.getString("content"), "createdBy", row.getLong("created_by"),
                "createdByName", name, "createdByActive", row.getBoolean("creator_active"),
                "createdAt", Values.dateTime(row.getTimestamp("created_at")),
                "updatedAt", Values.dateTime(row.getTimestamp("updated_at")));
    }

    private record DiaryIdentity(long creatorId, boolean deleted) {}
}
