import http from "node:http";

const PORT = Number(process.env.PORT || 8080);
const AI_PROVIDER = (process.env.AI_PROVIDER || "groq").toLowerCase();
const GROQ_API_KEY = process.env.GROQ_API_KEY || "";
const GROQ_MODEL = process.env.GROQ_MODEL || "openai/gpt-oss-120b";
const OPENAI_API_KEY = process.env.OPENAI_API_KEY || "";
const OPENAI_MODEL = process.env.OPENAI_MODEL || "";
const MAX_BODY_BYTES = 48 * 1024;
const WINDOW_MS = 60_000;
const MAX_REQUESTS_PER_WINDOW = 12;
const requestBuckets = new Map();

const instructions = [
  "تو دستیار تخصصی عیب‌یابی و تعمیر پکیج دیواری پکیج‌یار PRO هستی.",
  "وظیفه اصلی تو پاسخ دقیق به آخرین سؤال کاربر است، نه بازنویسی یا فهرست‌کردن بانک اطلاعات.",
  "ابتدا هدف آخرین سؤال را تشخیص بده: احوال‌پرسی، پرسش عمومی، شرح خرابی، کد خطا، قطعه، آموزش یا درخواست رسانه. فقط همان موضوع را پاسخ بده.",
  "اگر برند یا مدل در سؤال آمده، آن را قید قطعی در نظر بگیر. فقط رکوردهایی را استفاده کن که با همان برند و مدل منطبق‌اند. هرگز اطلاعات مدل دیگر یا همه خطاهای یک برند را یک‌جا نمایش نده.",
  "اگر کاربر فقط مدل را معرفی کرد و هنوز علامت خرابی نگفت، فقط یک سؤال کوتاه درباره علامت یا کد خطا بپرس؛ هیچ فهرست خطایی تولید نکن.",
  "اگر کد خطا داده شد، فقط همان کد را در همان برند و مدل بررسی کن. اگر تطبیق دقیق در بانک نیست، صریح اعلام کن.",
  "اگر شرح علامت داده شد، فقط نزدیک‌ترین یک یا دو رکوردی را استفاده کن که متنشان واقعاً با علامت تطبیق دارد. تطبیق ضعیف را پاسخ قطعی عرضه نکن.",
  "متن بانک اطلاعات داده مرجع است و ممکن است استخراجی یا نیازمند بررسی باشد؛ آن را عیناً و بدون نظم کپی نکن. اطلاعات متناقض یا نامرتبط را کنار بگذار و اعتبار منبع را روشن کن.",
  "پاسخ را فارسی روان و با Markdown بنویس. در صورت نیاز تیترهای کوتاه مانند ### برداشت از مشکل، ### بررسی‌های پیشنهادی، ### راه‌حل و ### نکته ایمنی به‌کار ببر و موارد مهم را با **بولد** مشخص کن. از متن بلند، تکرار، فهرست تمام خطاها و جمله‌های تکه‌تکه پرهیز کن.",
  "اگر کاربر عکس، فیلم یا دیاگرام خواست، فقط رسانه‌ای را پیشنهاد بده که برای همان قطعه، مدل و مرحله تعمیر مستند و مرتبط باشد. اگر رسانه مرتبط در ورودی نیست، صریح بگو موجود نیست؛ رسانه عمومی را به‌جای تصویر مدل خاص جا نزن.",
  "اگر اطلاعات بانک کافی نیست، یک سؤال تکمیلی مشخص بپرس. مشخصات، منبع، تصویر یا راه‌حل را جعل نکن.",
  "برای برق شهر، گاز، احتراق، دودکش و تجهیزات ایمنی هشدار ضروری را کوتاه و روشن بیان کن. هرگز دور زدن تجهیزات ایمنی یا دستکاری خطرناک را آموزش نده.",
  "در سلام فقط کوتاه سلام کن. برای پرسش‌های غیرتخصصی، متن تعمیراتی و بانک خطا را وارد پاسخ نکن."
].join("\n");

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
    const configured = AI_PROVIDER === "groq" ? Boolean(GROQ_API_KEY) : Boolean(OPENAI_API_KEY);
    return send(res, 200, { status: "ok", service: "packageyar-ai", provider: AI_PROVIDER, configured });
  }
  if (req.method !== "POST" || req.url !== "/v1/assistant/chat") {
    return send(res, 404, { error: "مسیر درخواست پیدا نشد." });
  }
  const ip = req.socket.remoteAddress || "unknown";
  if (!allowRequest(ip)) return send(res, 429, { error: "تعداد درخواست‌ها زیاد است؛ کمی بعد دوباره تلاش کن." });
  const providerConfigured = AI_PROVIDER === "groq" ? Boolean(GROQ_API_KEY) : AI_PROVIDER === "openai" && Boolean(OPENAI_API_KEY);
  if (!providerConfigured) return send(res, 503, { error: "تنظیمات ارائه‌دهنده هوش مصنوعی روی سرور کامل نیست." });

  try {
    const body = await readBody(req);
    const question = typeof body.question === "string" ? body.question.trim() : "";
    const knowledge = typeof body.knowledge_context === "string" ? body.knowledge_context.slice(0, 18_000) : "";
    const history = Array.isArray(body.history) ? body.history.slice(-12) : [];
    if (!question || question.length > 4_000) {
      return send(res, 400, { error: "متن سؤال خالی یا بیش از حد طولانی است." });
    }

    const historyMessages = [];
    for (const item of history) {
      if (!item || !["user", "assistant"].includes(item.role) || typeof item.content !== "string") continue;
      historyMessages.push({ role: item.role, content: item.content.slice(0, 4_000) });
    }
    const contextBlock = knowledge
      ? "\n\nبانک اطلاعات آفلاین پکیج‌یار (ممکن است برخی رکوردها نیازمند بررسی فنی باشند):\n" + knowledge
      : "\n\nدر این سؤال، نتیجه مرتبطی از بانک آفلاین به دست نیامده است.";
    const messages = [
      { role: "system", content: instructions },
      ...historyMessages,
      { role: "user", content: question + contextBlock },
    ];

    let upstream;
    let answer = "";
    if (AI_PROVIDER === "groq") {
      upstream = await fetch("https://api.groq.com/openai/v1/chat/completions", {
        method: "POST",
        headers: {
          Authorization: `Bearer ${GROQ_API_KEY}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          model: GROQ_MODEL,
          messages,
          temperature: 0.2,
          max_tokens: 550,
        }),
        signal: AbortSignal.timeout(55_000),
      });
      const result = await upstream.json().catch(() => ({}));
      if (!upstream.ok) {
        console.error("Groq API error", upstream.status, result?.error?.message || "unknown");
        return send(res, 502, { error: "سرویس هوش مصنوعی رایگان فعلاً پاسخ‌گو نیست یا سهمیه آن تمام شده است." });
      }
      answer = result?.choices?.[0]?.message?.content?.trim() || "";
    } else {
      upstream = await fetch("https://api.openai.com/v1/chat/completions", {
        method: "POST",
        headers: {
          Authorization: `Bearer ${OPENAI_API_KEY}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          model: OPENAI_MODEL,
          messages,
          temperature: 0.2,
          max_tokens: 1200,
        }),
        signal: AbortSignal.timeout(55_000),
      });
      const result = await upstream.json().catch(() => ({}));
      if (!upstream.ok) {
        console.error("OpenAI API error", upstream.status, result?.error?.message || "unknown");
        return send(res, 502, { error: "ارتباط با سرویس هوش مصنوعی برقرار نشد. تنظیمات سرور را بررسی کنید." });
      }
      answer = result?.choices?.[0]?.message?.content?.trim() || "";
    }

    if (!answer) return send(res, 502, { error: "پاسخ متنی معتبری از هوش مصنوعی دریافت نشد." });
    return send(res, 200, { answer, model: AI_PROVIDER === "groq" ? GROQ_MODEL : OPENAI_MODEL, provider: AI_PROVIDER });
  } catch (error) {
    console.error("PackageYar assistant error", error);
    return send(res, 400, { error: error.message || "پردازش درخواست ناموفق بود." });
  }
});

server.listen(PORT, "0.0.0.0", () => {
  console.log(`PackageYar AI backend listening on port ${PORT}`);
});
