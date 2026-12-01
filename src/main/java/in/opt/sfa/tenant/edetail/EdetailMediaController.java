package in.opt.sfa.tenant.edetail;

import in.opt.sfa.storage.FileStorageService;
import in.opt.sfa.tenant.context.TenantContext;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.util.List;
import java.util.Map;

/** Serves the media of a presentation to the player by the token of the showing (no login header can be sent by <img> / <video>). Range requests work, so a video can be seeked. */
@RestController
@RequestMapping("/api/public/edetail/media")
public class EdetailMediaController {
    private final EdetailMedia media;
    private final JdbcTemplate jdbc;
    private final FileStorageService storage;

    public EdetailMediaController(EdetailMedia media, JdbcTemplate jdbc, FileStorageService storage) { this.media = media; this.jdbc = jdbc; this.storage = storage; }

    @GetMapping("/{token}/{what}")
    public ResponseEntity<Resource> get(@PathVariable String token, @PathVariable String what) throws Exception {
        EdetailMedia.Grant g = media.check(token); if (g == null) return ResponseEntity.status(403).build();
        TenantContext.setCompanyCode(g.company());   // this path is outside the login filter: the tenant comes from the token
        try {
            String path, type;
            if (what.startsWith("cover-") || what.startsWith("end-")) {
                String col = what.startsWith("cover-") ? "cover" : "end"; long pid; try { pid = Long.parseLong(what.substring(what.indexOf('-') + 1)); } catch (NumberFormatException e) { return ResponseEntity.notFound().build(); }
                if (!g.presentationIds().contains(pid)) return ResponseEntity.notFound().build();
                Map<String, Object> p = jdbc.queryForList("SELECT " + col + "_image_path AS path, " + col + "_image_type AS type FROM edetail_presentation WHERE id = ?", pid).stream().findFirst().orElse(null);
                if (p == null || p.get("path") == null) return ResponseEntity.notFound().build(); path = (String) p.get("path"); type = (String) p.get("type");
            } else {
                long sid; try { sid = Long.parseLong(what); } catch (NumberFormatException e) { return ResponseEntity.notFound().build(); }
                List<Map<String, Object>> l = jdbc.queryForList("SELECT file_path, file_type, presentation_id FROM edetail_slide WHERE id = ?", sid); if (l.isEmpty() || !g.presentationIds().contains(((Number) l.get(0).get("presentation_id")).longValue())) return ResponseEntity.notFound().build();
                path = (String) l.get(0).get("file_path"); type = (String) l.get(0).get("file_type");
            }
            Path file = storage.pathOf(g.company(), path); if (!Files.isRegularFile(file)) return ResponseEntity.notFound().build();
            return ResponseEntity.ok().contentType(MediaType.parseMediaType(type)).header("X-Content-Type-Options", "nosniff").header(HttpHeaders.ACCEPT_RANGES, "bytes").header(HttpHeaders.CONTENT_DISPOSITION, "inline").cacheControl(CacheControl.maxAge(Duration.ofHours(1)).cachePrivate()).body(new FileSystemResource(file));
        } finally { TenantContext.clear(); }
    }
}
