const pageStyles = `
  :root {
    color-scheme: light dark;
    font-family: ui-rounded, -apple-system, BlinkMacSystemFont, "SF Pro Display", "Segoe UI", sans-serif;
    background: #f5f0e8;
    color: #29231f;
  }
  * { box-sizing: border-box; }
  body { margin: 0; min-height: 100vh; background: radial-gradient(circle at top, #fffaf2 0, #f5f0e8 52%, #eee6da 100%); }
  main { width: min(760px, calc(100% - 32px)); margin: 0 auto; padding: 56px 0 72px; }
  header { margin-bottom: 32px; }
  .eyebrow { color: #806852; font-size: 12px; font-weight: 750; letter-spacing: .13em; text-transform: uppercase; }
  h1 { margin: 10px 0 12px; font-family: ui-serif, Georgia, serif; font-size: clamp(38px, 8vw, 64px); font-weight: 500; letter-spacing: -.035em; line-height: .98; }
  .lede { max-width: 620px; color: #655b54; font-size: 18px; line-height: 1.55; }
  .updated { color: #806f62; font-size: 13px; }
  section { margin: 14px 0; padding: 24px; border: 1px solid rgba(62, 48, 38, .1); border-radius: 22px; background: rgba(255, 253, 249, .82); box-shadow: 0 10px 32px rgba(70, 50, 35, .045); }
  h2 { margin: 0 0 10px; font-family: ui-serif, Georgia, serif; font-size: 25px; font-weight: 550; letter-spacing: -.015em; }
  h3 { margin: 18px 0 6px; font-size: 15px; }
  p, li { color: #564c45; font-size: 15px; line-height: 1.65; }
  ul { margin: 8px 0 0; padding-left: 21px; }
  a { color: #6f4f38; font-weight: 650; text-underline-offset: 3px; }
  .action { display: inline-flex; min-height: 44px; align-items: center; margin-top: 8px; padding: 0 18px; border-radius: 13px; background: #29231f; color: #fffaf2; text-decoration: none; }
  footer { padding: 24px 4px 0; color: #806f62; font-size: 13px; }
  @media (prefers-color-scheme: dark) {
    :root { background: #171311; color: #f6eee6; }
    body { background: radial-gradient(circle at top, #2a211c 0, #171311 58%); }
    section { border-color: rgba(255,255,255,.08); background: rgba(41, 33, 29, .82); box-shadow: none; }
    .lede, p, li { color: #d0c2b7; }
    .updated, footer { color: #a99687; }
    .eyebrow, a { color: #d3ad8e; }
    .action { background: #f6eee6; color: #211a17; }
  }
`;

function document(title: string, description: string, body: string): string {
  return `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="description" content="${description}">
  <title>${title}</title>
  <style>${pageStyles}</style>
</head>
<body>${body}</body>
</html>`;
}

export const privacyPage = document(
  "Privacy Policy · LumaWithin",
  "How LumaWithin handles local wellness data and optional AI requests.",
  `<main>
    <header>
      <div class="eyebrow">LumaWithin · Privacy</div>
      <h1>Your story stays yours.</h1>
      <p class="lede">LumaWithin is designed to keep everyday goals, habits, logs, and reflections on your device. An AI request happens only after you review the evidence summary and explicitly approve sending it.</p>
      <p class="updated">Effective July 17, 2026</p>
    </header>

    <section>
      <h2>What stays on your device</h2>
      <p>Your goals, habits, habit completions, daily logs, actions, saved reflections, generated Compasses, experiments, and learnings are stored locally using Apple platform storage. LumaWithin does not require an account.</p>
      <p>You can remove this local information at any time from <strong>Settings → Reset local data</strong>. Removing the app also removes its local container, subject to your device and backup settings.</p>
    </section>

    <section>
      <h2>Optional Compass generation</h2>
      <p>When enough local evidence exists, LumaWithin can prepare a bounded summary. The app shows what will be sent and requires approval before contacting the backend.</p>
      <h3>The approved request may include</h3>
      <ul>
        <li>Dated stress and outdoor-time measurements and derived averages.</li>
        <li>Short, request-scoped evidence summaries and a hypothesis seed.</li>
        <li>Your latest weekly reflection only if you separately choose to include it.</li>
        <li>A random installation identifier used for abuse prevention and service safety.</li>
        <li>Standard network metadata, such as IP address and user agent, processed by hosting infrastructure.</li>
      </ul>
      <h3>The request does not include</h3>
      <p>Your name, email address, precise location, complete goals, raw log notes, advertising identifiers, contacts, photos, or any provider API key.</p>
    </section>

    <section>
      <h2>Why and how the data is processed</h2>
      <p>The summary is used only to moderate the request and generate one evidence-bound wellness hypothesis and a reversible seven-day experiment. It is not used for advertising or cross-app tracking.</p>
      <p>The backend hashes the random installation identifier before passing it to OpenAI as a safety identifier. The LumaWithin backend does not create a user profile or app database and its code does not intentionally log request bodies, reflections, model output, or raw installation identifiers.</p>
    </section>

    <section>
      <h2>Service providers and retention</h2>
      <p><a href="https://vercel.com/legal/privacy-policy">Vercel</a> hosts the secure backend and may process request and network metadata to operate and protect the service.</p>
      <p><a href="https://openai.com/policies/privacy-policy/">OpenAI</a> performs safety moderation and generation. LumaWithin sends Responses API requests with storage disabled. OpenAI states that API data is not used to train its models by default; under default API controls, customer content may still appear in abuse-monitoring logs retained for up to 30 days, or longer where legally required. See <a href="https://platform.openai.com/docs/models/default-usage-policies-by-endpoint">OpenAI’s API data controls</a>.</p>
      <p>LumaWithin does not retain a separate server-side copy that it can associate with an account. Provider processing and legally required retention remain governed by the providers’ terms and policies.</p>
    </section>

    <section>
      <h2>Your choices</h2>
      <ul>
        <li>Use the on-device experience without approving an AI request.</li>
        <li>Exclude your weekly reflection from a request.</li>
        <li>Use the clearly labeled private fallback when it is offered.</li>
        <li>Reset local data from Settings.</li>
      </ul>
    </section>

    <section>
      <h2>Security and wellness scope</h2>
      <p>Requests use HTTPS and the provider key remains on the server. No system can guarantee absolute security, so LumaWithin minimizes what it sends and limits request size.</p>
      <p>LumaWithin supports general wellness reflection. It is not a medical device and does not provide diagnosis, treatment, therapy, or emergency support.</p>
    </section>

    <section>
      <h2>Questions or changes</h2>
      <p>This policy may change as LumaWithin evolves. Material updates will be reflected here with a new effective date. For privacy questions or support, use the support page.</p>
      <a class="action" href="/api/support">Open support</a>
    </section>

    <footer>LumaWithin · Turn reflection into direction.</footer>
  </main>`,
);

export const supportPage = document(
  "Support · LumaWithin",
  "Help, troubleshooting, and contact options for LumaWithin.",
  `<main>
    <header>
      <div class="eyebrow">LumaWithin · Support</div>
      <h1>Find your way forward.</h1>
      <p class="lede">Quick help for the most common questions, plus a direct way to report a problem.</p>
    </header>

    <section>
      <h2>Compass generation is unavailable</h2>
      <ul>
        <li>Confirm the device has an internet connection.</li>
        <li>Wait a moment and retry if the service is busy or rate limited.</li>
        <li>Use the private fallback when offered; it does not contact the backend.</li>
      </ul>
    </section>

    <section>
      <h2>Not enough evidence</h2>
      <p>Continue logging outdoor time and a same-day stress score. LumaWithin deliberately waits for supporting and comparison days before suggesting an experiment.</p>
    </section>

    <section>
      <h2>Notifications are off</h2>
      <p>Open LumaWithin Settings, choose Reminders, and allow notifications in iOS Settings. LumaWithin schedules only the reminders you enable.</p>
    </section>

    <section>
      <h2>Delete local data</h2>
      <p>Open <strong>Settings → Reset local data</strong>. This removes goals, habits, logs, reflections, and Compass Loop records stored by the app on that device.</p>
    </section>

    <section>
      <h2>Contact support</h2>
      <p>Open a GitHub support request. Do not include sensitive reflections, health details, API keys, or other private information in a public issue.</p>
      <a class="action" href="https://github.com/bbastia/Reflection/issues/new">Create a support request</a>
      <p>For details about optional AI processing, read the <a href="/api/privacy">LumaWithin privacy policy</a>.</p>
    </section>

    <footer>LumaWithin · Turn reflection into direction.</footer>
  </main>`,
);

export function legalPageResponse(request: Request, html: string): Response {
  if (request.method !== "GET" && request.method !== "HEAD") {
    return new Response("Method Not Allowed", {
      status: 405,
      headers: { Allow: "GET, HEAD" },
    });
  }

  return new Response(request.method === "HEAD" ? null : html, {
    status: 200,
    headers: {
      "Cache-Control": "public, max-age=3600",
      "Content-Security-Policy": "default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'",
      "Content-Type": "text/html; charset=utf-8",
      "Referrer-Policy": "no-referrer",
      "X-Content-Type-Options": "nosniff",
    },
  });
}
