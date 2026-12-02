package app.petgrowth.common;

import java.sql.PreparedStatement;
import java.sql.Statement;

import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
@Profile("demo")
public class DemoData implements ApplicationRunner {
    private final JdbcTemplate jdbc;
    private final PasswordEncoder passwords;

    public DemoData(JdbcTemplate jdbc, PasswordEncoder passwords) {
        this.jdbc = jdbc;
        this.passwords = passwords;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments ignored) {
        Integer count = jdbc.queryForObject("SELECT COUNT(*) FROM `user` WHERE account IN (?, ?)", Integer.class,
                "13800001111", "13900002222");
        if (count != null && count > 0) {
            return;
        }
        long admin = addUser("13800001111", "小林");
        long member = addUser("13900002222", "阿May");
        long family = insert("INSERT INTO family (name) VALUES (?)", "小院一家");
        jdbc.update("INSERT INTO family_member (family_id, user_id, role) VALUES (?, ?, ?), (?, ?, ?)",
                family, admin, "ADMIN", family, member, "MEMBER");
        long cat = insert("INSERT INTO pet (family_id, name, type, breed, created_by) VALUES (?, ?, ?, ?, ?)",
                family, "咪咪", "猫", "英短", admin);
        long dog = insert("INSERT INTO pet (family_id, name, type, created_by) VALUES (?, ?, ?, ?)",
                family, "旺财", "狗", member);
        jdbc.update("INSERT INTO diary (family_id, pet_id, created_by, content) VALUES (?, ?, ?, ?), (?, ?, ?, ?)",
                family, cat, admin, "咪咪今天在窗台晒了太阳。", family, dog, member, "今天带旺财去了公园。");
    }

    private long addUser(String account, String nickname) {
        return insert("INSERT INTO `user` (account, nickname, password_hash) VALUES (?, ?, ?)",
                account, nickname, passwords.encode("abc12345"));
    }

    private long insert(String sql, Object... parameters) {
        GeneratedKeyHolder keys = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            for (int index = 0; index < parameters.length; index++) {
                statement.setObject(index + 1, parameters[index]);
            }
            return statement;
        }, keys);
        return keys.getKey().longValue();
    }
}
