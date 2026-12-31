.pragma library

function normalizeHost(rawIp) {
    var s = String(rawIp || "").trim();
    var schemeIdx = s.indexOf("://");
    if (schemeIdx >= 0) {
        s = s.substring(schemeIdx + 3);
    }
    var slashIdx = s.indexOf("/");
    if (slashIdx >= 0) {
        s = s.substring(0, slashIdx);
    }
    var atIdx = s.lastIndexOf("@");
    if (atIdx >= 0) {
        s = s.substring(atIdx + 1);
    }
    if (s.length > 0 && s.charAt(0) === "[") {
        var closeBracket = s.indexOf("]");
        if (closeBracket > 1) {
            return s.substring(1, closeBracket).trim();
        }
    } else {
        var parts = s.split(":");
        if (parts.length === 2) {
            s = parts[0];
        }
    }
    return s.trim();
}

function normalizeHostKey(rawIp) {
    return normalizeHost(rawIp).toLowerCase();
}

function rewriteLayoutViewportUrls(layout, oldIp, newIp) {
    if (!layout) return;
    var oldNorm = normalizeHostKey(oldIp);
    var newNorm = normalizeHost(newIp);
    if (oldNorm === "" || newNorm === "") return;
    var urlHost = newNorm.indexOf(":") !== -1 ? ("[" + newNorm + "]") : newNorm;
    var vpCount = typeof layout.count === "function" ? layout.count() : (layout.count || 0);
    for (var k = 0; k < vpCount; ++k) {
        var vp = layout.get(k);
        if (!vp || !vp.url) continue;
        var uriStr = String(vp.url);
        if (uriStr.indexOf("hikvision://") === -1) continue;
        var vpIp = normalizeHostKey(uriStr);
        if (vpIp === oldNorm) {
            var idx = uriStr.indexOf("hikvision://");
            var content = uriStr.substring(idx + 12);
            var slashIdx = content.indexOf("/");
            var chanId = (slashIdx !== -1 && slashIdx + 1 < content.length) ? content.substring(slashIdx + 1) : "1";
            var newUrl = "hikvision://" + urlHost + "/" + chanId;
            if (vp.url === newUrl) {
                vp.url = ""; // force refresh
            }
            vp.url = newUrl;
            if (vp.secondaryUrl && String(vp.secondaryUrl).indexOf("hikvision://") !== -1) {
                vp.secondaryUrl = newUrl;
            }
        }
    }
}

function rewriteCustomLayoutsRecorderIp(layoutsModel, oldIp, newIp) {
    if (!layoutsModel) return;
    for (var j = 0; j < layoutsModel.count; ++j) {
        var l = layoutsModel.get(j);
        if (l && !l.isNvr) {
            rewriteLayoutViewportUrls(l, oldIp, newIp);
        }
    }
}
