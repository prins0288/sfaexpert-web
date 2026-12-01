package in.opt.sfa.tenant.credentials;

import static org.junit.jupiter.api.Assertions.*;

import java.util.Map;
import org.junit.jupiter.api.Test;

/** The login mail: carries the details and the links, and nothing typed by a user can break the HTML. */
class UserCredentialMailTest {
    @Test void mailHasDetailsAndLinks() {
        String h = UserCredentialService.html(Map.of("PLAY_URL", "https://play.google.com/store/apps/details?id=x", "IOS_URL", "https://apps.apple.com/app/id1", "APP_NAME", "Acme SFA"), "https://sfa.example.com/", "Asha", "asha01", "p@ss<word>");
        assertTrue(h.contains("asha01")); assertTrue(h.contains("p@ss&lt;word&gt;")); assertFalse(h.contains("p@ss<word>"));
        assertTrue(h.contains("https://sfa.example.com/")); assertTrue(h.contains("Google Play")); assertTrue(h.contains("App Store")); assertTrue(h.contains("Acme SFA"));
    }

    @Test void noStoreLinksNoButtons() {
        String h = UserCredentialService.html(Map.of(), "https://sfa.example.com/", "Asha", "u", "p");
        assertFalse(h.contains("Google Play")); assertFalse(h.contains("App Store")); assertTrue(h.contains("Login now"));
    }
}
