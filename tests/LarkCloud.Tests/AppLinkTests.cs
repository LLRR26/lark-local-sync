using LarkCloud.Core;

namespace LarkCloud.Tests;

public class AppLinkTests
{
    [Fact]
    public void Lark_link_encodes_the_url() =>
        Assert.Equal("lark://applink.larksuite.com/client/web_url/open?mode=window&width=800&height=760&url=https%3A%2F%2Faccounts.larksuite.com%2Fdevice%3Fcode%3DAB-12",
            AppLink.WebUrl("lark", "https://accounts.larksuite.com/device?code=AB-12"));

    [Fact]
    public void Feishu_uses_its_own_scheme_and_host()
    {
        Assert.StartsWith("feishu://applink.feishu.cn/client/web_url/open?", AppLink.WebUrl("feishu", "https://x"));
        Assert.Equal("feishu", AppLink.Scheme("feishu"));
        Assert.Equal("lark", AppLink.Scheme("anything else"));
    }
}
