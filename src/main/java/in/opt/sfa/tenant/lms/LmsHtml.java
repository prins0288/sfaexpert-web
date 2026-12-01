package in.opt.sfa.tenant.lms;

import org.owasp.html.HtmlPolicyBuilder;
import org.owasp.html.PolicyFactory;

import java.util.regex.Pattern;

/** The HTML of a text lesson: formatting, lists, tables, links and pictures - nothing that runs. */
final class LmsHtml {
    private LmsHtml() { }
    private static final Pattern STYLE = Pattern.compile("(?i)^[a-z\\-:;#%.,()\\s0-9\"']{0,400}$");
    private static final Pattern IMG = Pattern.compile("^(https://[^\\s\"'<>]+|data:image/(png|jpeg|jpg|gif|webp);base64,[A-Za-z0-9+/=]+)$");
    private static final Pattern HREF = Pattern.compile("(?i)^(https?://|mailto:)[^\\s\"'<>]*$");
    static final PolicyFactory POLICY = new HtmlPolicyBuilder().allowElements("p", "div", "span", "br", "b", "strong", "i", "em", "u", "s", "ul", "ol", "li", "blockquote", "pre", "code", "h1", "h2", "h3", "h4", "h5", "table", "thead", "tbody", "tr", "td", "th", "hr", "a", "img", "font", "center", "small", "sub", "sup")
            .allowAttributes("style").matching(STYLE).globally().allowAttributes("align", "width", "height", "colspan", "rowspan", "border", "color", "size").globally()
            .allowAttributes("href").matching(HREF).onElements("a").allowAttributes("src").matching(IMG).onElements("img").allowAttributes("alt").onElements("img")
            .allowStandardUrlProtocols().allowUrlProtocols("mailto", "data").requireRelNofollowOnLinks().toFactory();
    static String clean(String html) { return html == null ? null : POLICY.sanitize(html); }
}
