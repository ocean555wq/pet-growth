package app.petgrowth.records;

import app.petgrowth.common.Actor;
import app.petgrowth.common.Api;
import app.petgrowth.common.Values;
import java.sql.Date;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class PetService {
    private static final String PET_SELECT = """
            SELECT p.id, p.name, p.type, p.breed, p.birth_date, p.note, p.created_at, p.created_by,
                   u.nickname, u.account,
                   (SELECT COUNT(*) FROM pet_sample s WHERE s.family_id = p.family_id AND s.pet_id = p.id) AS sample_count
              FROM pet p LEFT JOIN `user` u ON u.id = p.created_by
             WHERE p.family_id = ?
            """;

    private final JdbcTemplate jdbc;
    private final RecognizeSettings recognizeSettings;

    public PetService(JdbcTemplate jdbc, RecognizeSettings recognizeSettings) {
        this.jdbc = jdbc;
        this.recognizeSettings = recognizeSettings;
    }

    public List<Map<String, Object>> list(long familyId) {
        return jdbc.query(PET_SELECT + " ORDER BY p.id ASC", this::toPayload, familyId);
    }

    public Map<String, Object> detail(long familyId, long petId) {
        var matches = jdbc.query(PET_SELECT + " AND p.id = ?", this::toPayload, familyId, petId);
        if (matches.isEmpty()) {
            throw Api.fail(404, 30001, "宠物不存在");
        }
        return matches.get(0);
    }

    void requirePet(long familyId, long petId) {
        boolean exists = !jdbc.queryForList(
                "SELECT id FROM pet WHERE family_id = ? AND id = ?", Long.class, familyId, petId).isEmpty();
        if (!exists) {
            throw Api.fail(404, 30001, "宠物不存在");
        }
    }

    @Transactional
    public Map<String, Object> create(Actor actor, Map<String, Object> body) {
        long familyId = actor.requireFamily();
        String name = Values.text(body, "name", 1, 32);
        String type = Values.text(body, "type", 1, 32);
        String breed = Values.optional(body, "breed", 64);
        LocalDate birthDate = Values.date(body.get("birthDate"), "birthDate");
        String note = Values.optional(body, "note", 500);
        var now = Values.now();
        var keys = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            var statement = connection.prepareStatement("""
                    INSERT INTO pet (family_id, name, type, breed, birth_date, note, created_at, updated_at, created_by)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """, Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, familyId);
            statement.setString(2, name);
            statement.setString(3, type);
            statement.setString(4, breed);
            statement.setDate(5, birthDate == null ? null : Date.valueOf(birthDate));
            statement.setString(6, note);
            statement.setTimestamp(7, now);
            statement.setTimestamp(8, now);
            statement.setLong(9, actor.userId());
            return statement;
        }, keys);
        return detail(familyId, keys.getKey().longValue());
    }

    @Transactional
    public Map<String, Object> edit(Actor actor, long petId, Map<String, Object> body) {
        long familyId = actor.requireFamily();
        actor.requireAdmin();
        requirePet(familyId, petId);

        Map<String, Object> updates = new LinkedHashMap<>();
        if (body.containsKey("name")) {
            updates.put("name", Values.text(body, "name", 1, 32));
        }
        if (body.containsKey("type")) {
            updates.put("type", Values.text(body, "type", 1, 32));
        }
        if (body.containsKey("breed")) {
            updates.put("breed", Values.optional(body, "breed", 64));
        }
        if (body.containsKey("birthDate")) {
            LocalDate birthDate = Values.date(body.get("birthDate"), "birthDate");
            updates.put("birth_date", birthDate == null ? null : Date.valueOf(birthDate));
        }
        if (body.containsKey("note")) {
            updates.put("note", Values.optional(body, "note", 500));
        }
        if (!updates.isEmpty()) {
            updates.put("updated_at", Values.now());
            String assignments = String.join(", ", updates.keySet().stream().map(column -> column + " = ?").toList());
            List<Object> arguments = new ArrayList<>(updates.values());
            arguments.add(familyId);
            arguments.add(petId);
            jdbc.update("UPDATE pet SET " + assignments + " WHERE family_id = ? AND id = ?", arguments.toArray());
        }
        return detail(familyId, petId);
    }

    private Map<String, Object> toPayload(ResultSet row, int index) throws SQLException {
        long sampleCount = row.getLong("sample_count");
        Map<String, Object> payload = Api.fields("id", row.getLong("id"), "name", row.getString("name"),
                "type", row.getString("type"), "sampleCount", sampleCount,
                "recognizable", sampleCount >= recognizeSettings.sampleMinCount(),
                "createdAt", Values.dateTime(row.getTimestamp("created_at")), "createdBy", row.getLong("created_by"));
        String breed = row.getString("breed");
        if (breed != null) {
            payload.put("breed", breed);
        }
        Date birthDate = row.getDate("birth_date");
        if (birthDate != null) {
            payload.put("birthDate", birthDate.toString());
        }
        String note = row.getString("note");
        if (note != null) {
            payload.put("note", note);
        }
        String account = row.getString("account");
        if (account != null) {
            payload.put("createdByName", Values.displayName(row.getString("nickname"), account));
        }
        return payload;
    }
}
