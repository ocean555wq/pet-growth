package app.petgrowth.account;

import app.petgrowth.common.Actor;
import app.petgrowth.common.Api;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/families")
class FamilyController {
    private final FamilyService families;

    FamilyController(FamilyService families) {
        this.families = families;
    }

    @GetMapping("/current")
    Object current(@RequestAttribute("actor") Actor actor) {
        return Api.ok(families.current(actor));
    }

    @PostMapping
    Object create(@RequestAttribute("actor") Actor actor, @RequestBody NewFamily body) {
        return Api.created(families.create(actor, body.name()));
    }

    @PostMapping("/join")
    Object join(@RequestAttribute("actor") Actor actor, @RequestBody Invite body) {
        return Api.ok(families.join(actor, body.inviteCode()));
    }

    @PostMapping("/invite-code")
    Object invite(@RequestAttribute("actor") Actor actor) {
        return Api.ok(families.regenerateInvite(actor));
    }

    @DeleteMapping("/members/{userId}")
    Object remove(@RequestAttribute("actor") Actor actor, @PathVariable long userId) {
        families.remove(actor, userId);
        return Api.noContent();
    }

    @PostMapping("/members/{userId}/transfer")
    Object transfer(@RequestAttribute("actor") Actor actor, @PathVariable long userId) {
        return Api.ok(families.transfer(actor, userId));
    }

    @PostMapping("/leave")
    Object leave(@RequestAttribute("actor") Actor actor) {
        families.leave(actor);
        return Api.noContent();
    }

    @PostMapping("/dissolve")
    Object dissolve(@RequestAttribute("actor") Actor actor, @RequestBody Dissolve body) {
        families.dissolve(actor, body.confirmName());
        return Api.noContent();
    }

    private record NewFamily(String name) {}
    private record Invite(String inviteCode) {}
    private record Dissolve(String confirmName) {}
}
