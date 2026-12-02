package app.petgrowth.account;

import app.petgrowth.common.Actor;
import app.petgrowth.common.Api;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/auth")
class AccountController {
    private final AccountService accounts;

    AccountController(AccountService accounts) {
        this.accounts = accounts;
    }

    @PostMapping("/register")
    Object register(@RequestBody Credentials body) {
        return Api.created(accounts.register(body.account(), body.password(), body.nickname()));
    }

    @PostMapping("/login")
    Object login(@RequestBody Credentials body) {
        return Api.ok(accounts.login(body.account(), body.password()));
    }

    @PostMapping("/refresh")
    Object refresh(@RequestBody Refresh body) {
        return Api.ok(accounts.refresh(body.refreshToken()));
    }

    @PostMapping("/logout")
    Object logout(@RequestAttribute("actor") Actor actor) {
        accounts.logout(actor.userId());
        return Api.noContent();
    }

    private record Credentials(String account, String password, String nickname) {}
    private record Refresh(String refreshToken) {}
}
