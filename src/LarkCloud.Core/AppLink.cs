namespace LarkCloud.Core;

/// <summary>Lark AppLink links that open a web page inside the Lark desktop client instead of the browser
/// (open.larksuite.com → AppLink → "Open the web-view in Lark to access the specified URL").</summary>
public static class AppLink
{
    /// <summary>The URL scheme the desktop client registers for this brand ("lark" or "feishu").</summary>
    public static string Scheme(string brand) => brand == "feishu" ? "feishu" : "lark";

    /// <summary>A link that opens <paramref name="url"/> in its own Lark window. Needs Lark 7.5 or newer.</summary>
    public static string WebUrl(string brand, string url)
    {
        var host = brand == "feishu" ? "applink.feishu.cn" : "applink.larksuite.com";
        return $"{Scheme(brand)}://{host}/client/web_url/open?mode=window&width=800&height=760&url={Uri.EscapeDataString(url)}";
    }
}
