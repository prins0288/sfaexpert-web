package in.opt.sfa.tenant.edetail;

import static org.junit.jupiter.api.Assertions.*;

import org.junit.jupiter.api.Test;

/** The upload check: the extension decides the kind, the first bytes must agree, sizes are limited. */
class EdetailClassifyTest {
    private static final byte[] PNG = {(byte) 0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
    private static final byte[] JPG = {(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, (byte) 0xE0, 0, 0};
    private static final byte[] PDF = "%PDF-1.4\n".getBytes();
    private static final byte[] MP4 = {0, 0, 0, 0x20, 'f', 't', 'y', 'p', 'i', 's', 'o', 'm', 0, 0};

    @Test void realFilesAreAccepted() {
        assertEquals("IMAGE", EdetailAdminService.classify("a.png", PNG, 10)[0]);
        assertEquals("image/jpeg", EdetailAdminService.classify("a.JPG", JPG, 10)[1]);
        assertEquals("PDF", EdetailAdminService.classify("a.pdf", PDF, 10)[0]);
        assertEquals("VIDEO", EdetailAdminService.classify("a.mp4", MP4, 10)[0]);
    }

    @Test void wrongContentIsRefused() {
        assertThrows(IllegalArgumentException.class, () -> EdetailAdminService.classify("a.png", PDF, 10));
        assertThrows(IllegalArgumentException.class, () -> EdetailAdminService.classify("a.pdf", PNG, 10));
        assertThrows(IllegalArgumentException.class, () -> EdetailAdminService.classify("a.mp4", PNG, 10));
    }

    @Test void otherTypesAndBigFilesAreRefused() {
        assertThrows(IllegalArgumentException.class, () -> EdetailAdminService.classify("a.svg", "<svg/>".getBytes(), 10));
        assertThrows(IllegalArgumentException.class, () -> EdetailAdminService.classify("a.exe", PNG, 10));
        assertThrows(IllegalArgumentException.class, () -> EdetailAdminService.classify("a.png", PNG, 16L * 1024 * 1024));
    }
}
