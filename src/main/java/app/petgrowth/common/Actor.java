package app.petgrowth.common;

public record Actor(long userId, Long familyId, String role) {
    public long requireFamily() {
        if (familyId == null) {
            throw Api.fail(404, 20008, "当前用户无家庭");
        }
        return familyId;
    }

    public void requireAdmin() {
        requireFamily();
        if (!"ADMIN".equals(role)) {
            throw Api.fail(403, 40300, "无操作权限");
        }
    }

    public boolean canManage(long creator) {
        return userId == creator || "ADMIN".equals(role);
    }
}
