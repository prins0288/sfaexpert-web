package in.opt.sfa.tenant.edetail;

import org.springframework.stereotype.Component;

import java.security.SecureRandom;
import java.util.Base64;
import java.util.concurrent.ConcurrentHashMap;

/**
 * The pictures, videos and pdfs of a presentation are played by the browser itself (<img>, <video>, pdf.js), which cannot send the login header. So when a showing starts, the server hands out a long random token that is valid for
 * the brands (presentations) of ONE showing of ONE company for a few hours; the media address carries it. A video needs range requests (seeking), which the file endpoint supports.
 */
@Component
public class EdetailMedia {
    public record Grant(String company, java.util.Set<Long> presentationIds, String empId, long expiresAt) { }
    private static final long TTL_MS = 8L * 60 * 60 * 1000;
    private final ConcurrentHashMap<String, Grant> grants = new ConcurrentHashMap<>();
    private final SecureRandom rng = new SecureRandom();

    public String issue(String company, java.util.Set<Long> presentationIds, String empId) {
        purge(); byte[] b = new byte[24]; rng.nextBytes(b); String t = Base64.getUrlEncoder().withoutPadding().encodeToString(b);
        grants.put(t, new Grant(company, java.util.Set.copyOf(presentationIds), empId, System.currentTimeMillis() + TTL_MS)); return t;
    }

    public Grant check(String token) { Grant g = token == null ? null : grants.get(token); if (g == null) return null; if (g.expiresAt() < System.currentTimeMillis()) { grants.remove(token); return null; } return g; }

    private void purge() { long now = System.currentTimeMillis(); if (grants.size() > 2000) grants.values().removeIf(g -> g.expiresAt() < now); }
}
