package in.opt.sfa.tenant.mailbox;

import in.opt.sfa.common.entity.TenantConfig;
import in.opt.sfa.common.repository.TenantConfigRepository;
import in.opt.sfa.tenant.context.TenantContext;
import in.opt.sfa.tenant.datasource.TenantDataSourceManager;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.function.Consumer;

/** Runs a background job once for every tenant: binds the tenant to the thread (so tenant repositories route to its database) and always clears it. One tenant failing never stops the others. Only tenants whose database is already open (someone is using the application) are visited. */
@Component
public class TenantRunner {
    private static final Logger log = LoggerFactory.getLogger(TenantRunner.class);
    private final TenantConfigRepository tenants;
    private final TenantDataSourceManager pools;

    public TenantRunner(TenantConfigRepository tenants, TenantDataSourceManager pools) { this.tenants = tenants; this.pools = pools; }

    public void forEachTenant(Consumer<String> job) {
        List<TenantConfig> all;
        try { all = tenants.findAll(); } catch (RuntimeException e) { log.warn("Mail jobs: the tenant list cannot be read: {}", e.getMessage()); return; }
        for (TenantConfig t : all) {
            String code = t.getCompanyCode(); if (code == null) continue;
            if (!pools.isOpen(code)) continue;   // nobody of this company is using the application now: its database is NOT opened just for a background job
            try { TenantDataSourceManager.BACKGROUND.set(Boolean.TRUE); TenantContext.setCompanyCode(code); job.accept(code); }
            catch (Exception e) { log.warn("Mail job failed for tenant {}: {}", code, e.getMessage()); }
            finally { TenantContext.clear(); TenantDataSourceManager.BACKGROUND.remove(); }
        }
    }
}
