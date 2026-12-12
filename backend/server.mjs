import http from "node:http";

const PORT = Number(process.env.PORT || 8080);
const OPENAI_API_KEY = process.env.OPENAI_API_KEY || "";
const OPENAI_MODEL = process.env.OPENAI_MODEL || "gpt-6.3-astra";
const MAX_BODY_BYTES = 48 * 1024;
const WINDOW_MS = 60_000;
const MAX_REQUESTS_PER_WINDOW = 12;
const requestBuckets = new Map();

const instructions = `تو «متخصص هوشمند پکیج‌یار PRO» هستی و به تعمیرکاران پکیج دیواری کمک می‌کنی.
پاسخ را فارسی، روشن، مرحله‌ای و فنی بنویس.
ابتدا برند، مدل، نوع دستگاه و نشانه دقیق خرابی را در نظر بگیر. اگر اطلاعات کافی نیست، فقط مهم‌ترین سؤال تکمیلی را بپرس.
ابتدا محتوای بانک فنی کارلند که در پیام کاربر آمده را بررسی کن. اگر داده‌ای در بانک نیست، صریح بگو که پاسخ بر پایه دانش عمومی فنی است و منبع اختصاصی تأییدشده در دسترس نیست.
هرگز اطلاعات حدسی را به‌عنوان مشخصات قطعی سازنده یا منبع رسمی معرفی نکن. کد خطا بین برندها و مدل‌ها متفاوت است.
برای برق شهر، گاز، احتراق، دودکش، مبدل داغ و تجهیزات ایمنی، هشدار روشن بده؛ دستور خطرناک یا دور زدن تجهیزات ایمنی ارائه نکن و کار تخصصی را به سرویسکار مجاز ارجاع بده.
پاسخ پیشنهادی را با این ترتیب تنظیم کن: برداشت اولیه، بررسی‌های ایمن، علت‌های محتمل به ترتیب اولویت، اقدام بعدی، هشدار ایمنی و میزان اطمینان.`;

function send(res, status, payload) {
  const body = JSON.stringify(payload);
  res.writeHead(status, {
    "Content-Type": "application/json; charset=utf-8",
    "Content-Length": Buffer.byteLength(body),
    "Cache-Control": "no-store",
    "Access-Control-Allow-Origin": process.env.CORS_ORIGIN || "*",
    "Access-Control-Allow-Headers": "Content-Type",
    "Access-Control-Allow-Methods": "POST, OPTIONS, GET",
  });
  res.end(body);
}

function allowRequest(ip) {
  const now = Date.now();
  const bucket = requestBuckets.get(ip);
  if (!bucket || now - bucket.startedAt >= WINDOW_MS) {
    requestBuckets.set(ip, { startedAt: now, count: 1 });
    return true;
  }
  bucket.count += 1;
  return bucket.count <= MAX_REQUESTS_PER_WINDOW;
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    let size = 0;
    const chunks = [];
    req.on("data", (chunk) => {
      size += chunk.length;
      if (size > MAX_BODY_BYTES) {
        reject(new Error("درخواست بیش از حد بزرگ است."));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });
    req.on("end", () => {
      try {
        resolve(JSON.parse(Buffer.concat(chunks).toString("utf8")));
      } catch {
        reject(new Error("ساختار درخواست معتبر نیست."));
      }
    });
    req.on("error", reject);
  });
}

const server = http.createServer(async (req, res) => {
  if (req.method === "OPTIONS") {
    res.writeHead(204, {
      "Access-Control-Allow-Origin": process.env.CORS_ORIGIN || "*",
      "Access-Control-Allow-Headers": "Content-Type",
      "Access-Control-Allow-Methods": "POST, OPTIONS, GET",
      "Cache-Control": "no-store",
    });
    return res.end();
  }
  if (req.method === "GET" && req.url === "/health") {
    return send(res, 200, { status: "ok", service: "packageyar-ai", configured: Boolean(OPENAI_API_KEY) });
  }
  if (req.method !== "POST" || req.url !== "/v1/assistant/chat") {
    return send(res, 404, { error: "مسیر درخواست پیدا نشد." });
  }
  const ip = req.socket.remoteAddress || "unknown";
  if (!allowRequest(ip)) return send(res, 429, { error: "تعداد درخواست‌ها زیاد است؛ کمی بعد دوباره تلاش کن." });
  if (!OPENAI_API_KEY) return send(res, 503, { error: "کلید اتصال هوش مصنوعی روی سرور تنظیم نشده است." });

  try {
    const body = await readBody(req);
    const question = typeof body.question === "string" ? body.question.trim() : "";
    const knowledge = typeof body.knowledge_context === "string" ? body.knowledge_context.slice(0, 18_000) : "";
    const history = Array.isArray(body.history) ? body.history.slice(-12) : [];
    if (!question || question.length > 4_000) {
      return send(res, 400, { error: "متن سؤال خالی یا بیش از حد طولانی است." });
    }

    const input = [];
    for (const item of history) {
      if (!item || !["user", "assistant"].includes(item.role) || typeof item.content !== "string") continue;
      input.push({ role: item.role, content: item.content.slice(0, 4_000) });
    }
    const contextBlock = knowledge
      ? "\n\nبانک اطلاعات آفلاین پکیج‌یار (ممکن است برخی رکوردها نیازمند بررسی فنی باشند):\n" + knowledge
      : "\n\nدر این سؤال، نتیجه مرتبطی از بانک آفلاین به دست نیامده است.";
    input.push({ role: "user", content: question + contextBlock });

    const upstream = await fetch("https://api.openai.com/v1/responses", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${OPENAI_API_KEY}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        model: OPENAI_MODEL,
        instructions,
        input,
        store: false,
        max_output_tokens: 1200,
      }),
      signal: AbortSignal.timeout(55_000),
    });

    const result = await upstream.json().catch(() => ({}));
    if (!upstream.ok) {
      const detail = result?.error?.message || "سرویس هوش مصنوعی درخواست را نپذیرفت.";
      console.error("OpenAI API error", upstream.status, detail);
      return send(res, 502, { error: "ارتباط با سرویس هوش مصنوعی برقرار نشد. تنظیمات سرور را بررسی کنید." });
    }

    const answer = (result.output || [])
      .filter((item) => item.type === "message")
      .flatMap((item) => item.content || [])
      .filter((item) => item.type === "output_text")
      .map((item) => item.text || "")
      .join("\n")
      .trim();

    if (!answer) return send(res, 502, { error: "پاسخ متنی معتبری از هوش مصنوعی دریافت نشد." });
    return send(res, 200, { answer, model: OPENAI_MODEL });
  } catch (error) {
    console.error("PackageYar assistant error", error);
    return send(res, 400, { error: error.message || "پردازش درخواست ناموفق بود." });
  }
});

server.listen(PORT, "0.0.0.0", () => {
  console.log(`PackageYar AI backend listening on port ${PORT}`);
});
