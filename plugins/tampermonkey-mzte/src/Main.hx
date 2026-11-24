import actions.ClearCookiesAction;
import actions.ToggleStyleAction;
import actions.InfoAction;
import js.Browser;

using Lambda;

final SITE_PLUGINS:Map<String, () -> ISitePlugin> = [];
final SITE_STYLES = Macro.siteStyles();

// A class added to elements we insert so that other userscripts know not to remove them.
final KEEP_CLASS = "mzte-keep";

function main() {
    var ownStyle = Browser.document.createStyleElement();
    ownStyle.innerHTML = Macro.fileContent("own_style.css");
    ownStyle.classList.add(KEEP_CLASS);

    var style = Browser.document.createStyleElement();
    style.innerHTML = Macro.fileContent("style.css");
    style.classList.add(KEEP_CLASS);

    Browser.document.addEventListener("DOMContentLoaded", () -> {
        Browser.document.head.appendChild(ownStyle);

        if (!actions.ToggleStyleAction.blacklist.has(Browser.window.location.hostname)) {
            Browser.document.head.appendChild(style);
        }

        final siteStyle = SITE_STYLES[Browser.window.location.hostname];
        if (siteStyle != null) {
            var siteStyleElem = Browser.document.createStyleElement();
            siteStyleElem.innerHTML = siteStyle;
            Browser.document.head.appendChild(siteStyleElem);
            Browser.console.log("added site style: ", siteStyleElem);
        }

        final sitePlugin = SITE_PLUGINS[Browser.window.location.hostname];
        if (sitePlugin != null) {
            sitePlugin().onContentLoaded();
        }
    });

    [new InfoAction(), new ToggleStyleAction(style), new ClearCookiesAction(),].iter(a -> a.register());
}
