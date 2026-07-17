import { describe, expect, it } from "vitest";

import privacyEndpoint from "../api/privacy";
import supportEndpoint from "../api/support";

describe("public legal and support pages", () => {
  it("serves a transparent privacy policy with hardened headers", async () => {
    const response = privacyEndpoint.fetch(
      new Request("https://example.com/api/privacy"),
    );

    expect(response.status).toBe(200);
    expect(response.headers.get("content-type")).toBe(
      "text/html; charset=utf-8",
    );
    expect(response.headers.get("content-security-policy")).toContain(
      "default-src 'none'",
    );
    const html = await response.text();
    expect(html).toContain("LumaWithin");
    expect(html).toContain("Your story stays yours.");
    expect(html).toContain("random installation identifier");
    expect(html).toContain("up to 30 days");
  });

  it("serves support instructions without collecting form data", async () => {
    const response = supportEndpoint.fetch(
      new Request("https://example.com/api/support"),
    );

    expect(response.status).toBe(200);
    const html = await response.text();
    expect(html).toContain("LumaWithin");
    expect(html).toContain("Find your way forward.");
    expect(html).toContain("Reset local data");
    expect(html).not.toContain("<form");
  });

  it("supports HEAD and rejects mutation methods", async () => {
    const head = privacyEndpoint.fetch(
      new Request("https://example.com/api/privacy", { method: "HEAD" }),
    );
    expect(head.status).toBe(200);
    await expect(head.text()).resolves.toBe("");

    const post = supportEndpoint.fetch(
      new Request("https://example.com/api/support", { method: "POST" }),
    );
    expect(post.status).toBe(405);
    expect(post.headers.get("allow")).toBe("GET, HEAD");
  });
});
