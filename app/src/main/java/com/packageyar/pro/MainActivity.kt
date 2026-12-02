package com.packageyar.pro

import android.app.Activity
import android.os.Bundle
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.view.View
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast

class MainActivity : Activity() {
    private val navy = Color.rgb(13, 25, 47)
    private val blue = Color.rgb(218, 174, 88)
    private val gold = Color.rgb(242, 198, 104)
    private val ink = Color.rgb(226, 232, 242)
    private val muted = Color.rgb(166, 178, 196)
    private val pale = Color.rgb(8, 16, 31)
    private val white = Color.rgb(21, 35, 58)
    private lateinit var root: LinearLayout

    private data class Section(val title: String, val subtitle: String, val icon: String)

    private val sections = listOf(
        Section("عیب‌یابی هوشمند", "راهنمای مرحله‌به‌مرحله بررسی ایراد دستگاه", "⌕"),
        Section("انتخاب برند و مدل پکیج", "اطلاعات فنی را بر اساس دستگاه انتخاب کنید", "▦"),
        Section("جستجوی کد خطا", "کد خطا را وارد کنید و نتیجه معتبر را بیابید", "!"),
        Section("راهنمای تعمیر قطعات", "عملکرد و روش بررسی قطعات پکیج", "⚙"),
        Section("نقشه و شماتیک برد", "مرجع نقشه‌ها و مسیرهای بررسی برد", "⌗"),
        Section("آموزش تصویری تعمیرات", "آموزش‌های کاربردی برای تکنسین‌ها", "▶"),
        Section("ابزارهای محاسباتی", "ابزارهای کمکی و محاسبات فنی", "＋"),
        Section("سوابق تعمیرات", "گزارش سرویس‌ها و تعمیرهای ثبت‌شده", "▤"),
        Section("علاقه‌مندی‌ها", "مطالبی که برای دسترسی سریع ذخیره کرده‌اید", "♡"),
        Section("پروفایل و اشتراک", "مدیریت حساب و وضعیت اشتراک", "♙")
    )

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = navy
        window.navigationBarColor = navy
        root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setBackgroundColor(pale)
        }
        setContentView(root)
        showHome()
    }

    private fun showHome() {
        root.removeAllViews()
        root.addView(header("پکیج‌یار هوشمند", "دستیار تخصصی تعمیر و عیب‌یابی پکیج", false))
        val scroll = ScrollView(this)
        val body = column(18)
        body.addView(text("سلام، به پکیج‌یار خوش آمدید", 20, ink, true))
        body.addView(text("ابزار موردنظر را انتخاب کنید", 13, muted, false))
        val grid = column(10)
        sections.forEach { section ->
            val card = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                layoutDirection = View.LAYOUT_DIRECTION_RTL
                gravity = Gravity.CENTER_VERTICAL
                setPadding(14, 15, 14, 15)
                background = rounded(white, 16, gold, 1)
                isClickable = true
                isFocusable = true
                setOnClickListener { showSection(section.title) }
            }
            val icon = TextView(this).apply {
                text = section.icon
                textSize = 23f
                gravity = Gravity.CENTER
                setTextColor(gold)
                background = rounded(navy, 12, gold, 1)
            }
            card.addView(icon, LinearLayout.LayoutParams(48, 48))
            val labels = column(4).apply {
                setPadding(12, 0, 0, 0)
                addView(text(section.title, 15, ink, true))
                addView(text(section.subtitle, 11, muted, false))
            }
            card.addView(labels, LinearLayout.LayoutParams(0, -2, 1f))
            card.addView(text("‹", 25, gold, true))
            grid.addView(card)
        }
        body.addView(grid)
        body.addView(text("پکیج‌یار PRO  •  نسخه پایه در حال توسعه", 11, muted, false).apply {
            gravity = Gravity.CENTER
            setPadding(0, 8, 0, 8)
        })
        scroll.addView(body)
        root.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
    }

    private fun showSection(title: String) {
        root.removeAllViews()
        root.addView(header(title, "پکیج‌یار هوشمند", true))
        val scroll = ScrollView(this)
        val body = column(16)
        body.addView(text(sectionIntro(title), 14, ink, false))
        when (title) {
            "جستجوی کد خطا" -> {
                body.addView(text("کد خطا را وارد کنید", 14, ink, true))
                val input = EditText(this).apply {
                    hint = "مثلاً کد نمایش‌داده‌شده روی دستگاه"
                    textSize = 14f
                    isSingleLine = true
                    setPadding(14, 12, 14, 12)
                    background = rounded(white, 12, gold, 1)
                }
                body.addView(input)
                body.addView(actionButton("جستجو") {
                    val query = input.text.toString().trim()
                    body.findViewWithTag<View>("error_results")?.let { body.removeView(it) }
                    val results = searchErrorDatabase(query)
                    val resultBox = column(10).apply { tag = "error_results" }
                    if (query.isBlank()) {
                        resultBox.addView(warning("ابتدا کد خطا را وارد کنید."))
                    } else if (results.isEmpty()) {
                        resultBox.addView(infoCard("نتیجه‌ای پیدا نشد", "کد را همراه با برند و مدل دقیق دستگاه بررسی کنید. ممکن است این کد هنوز در بانک اطلاعات ثبت نشده باشد."))
                    } else {
                        results.forEach { item ->
                            resultBox.addView(infoCard("${item.optString("brand")} • ${item.optString("code")}", item.optString("summary")))
                            val models = item.optJSONArray("compatible_models")
                            if (models != null) resultBox.addView(text("مدل‌های مرجع: " + (0 until models.length()).joinToString("، ") { models.optString(it) }, 11, muted, false))
                            val causes = item.optJSONArray("possible_causes")
                            if (causes != null) {
                                resultBox.addView(text("علت‌های احتمالی", 14, ink, true))
                                for (i in 0 until causes.length()) resultBox.addView(text("• ${causes.optString(i)}", 12, ink, false))
                            }
                            val checks = item.optJSONArray("safe_checks")
                            if (checks != null) {
                                resultBox.addView(text("بررسی‌های اولیه ایمن", 14, ink, true))
                                for (i in 0 until checks.length()) resultBox.addView(text("• ${checks.optString(i)}", 12, ink, false))
                            }
                            if (item.optString("solution").isNotBlank()) resultBox.addView(infoCard("راه‌حل و اقدام پیشنهادی", item.optString("solution")))
                            resultBox.addView(warning(item.optString("safety")))
                            if (item.optString("source").isNotBlank()) resultBox.addView(text("منبع: " + item.optString("source"), 10, muted, false))
                            val verificationLabel = if (item.optString("status") == "verified") "تأییدشده" else "نیازمند تطبیق با دفترچه مدل"
                            resultBox.addView(text("وضعیت داده: $verificationLabel", 11, muted, false))
                        }
                    }
                    body.addView(resultBox)
                })
            }
            "انتخاب برند و مدل پکیج" -> {
                body.addView(text("برندهای دارای اطلاعات ثبت‌شده", 16, ink, true))
                val entries = loadErrorEntries()
                val brands = entries.map { it.optString("brand") }.filter { it.isNotBlank() }.distinct().sorted()
                if (brands.isEmpty()) body.addView(warning("بانک اطلاعات بارگذاری نشد؛ فایل بانک خطا را بررسی کنید."))
                brands.forEach { brand ->
                    val count = entries.count { it.optString("brand") == brand }
                    body.addView(optionCard(brand, "$count کد خطای ثبت‌شده • مشاهده مدل‌ها") { showBrandModels(brand) })
                }
                body.addView(text("برندهای دیگر پس از افزودن دفترچه رسمی و داده تأییدشده نمایش داده می‌شوند.", 11, muted, false))
            }
            "عیب‌یابی هوشمند" -> {
                body.addView(text("نشانه اصلی دستگاه را انتخاب کنید", 15, ink, true))
                listOf("دستگاه روشن نمی‌شود", "آب گرم مصرفی مشکل دارد", "رادیاتورها گرم نمی‌شوند", "فشار مدار افت می‌کند", "صدای غیرعادی یا نشتی مشاهده می‌شود").forEach { symptom ->
                    body.addView(optionCard(symptom, "مشاهده مراحل بررسی اولیه") { showDiagnosticGuide(symptom) })
                }
                body.addView(warning("این راهنما فقط بررسی اولیه است. بازکردن محفظه احتراق، کار با گاز و اندازه‌گیری برق شهر باید توسط تکنسین صلاحیت‌دار انجام شود."))
            }
            "راهنمای تعمیر قطعات" -> {
                listOf("پمپ سیرکولاسیون", "شیر سه‌طرفه", "سنسور NTC", "فن و پرشر سوئیچ هوا", "الکترود جرقه و تشخیص شعله", "مبدل حرارتی").forEach {
                    body.addView(optionCard(it, "شرح عملکرد و روش بررسی") {
                        Toast.makeText(this, "راهنمای تأییدشده این قطعه در حال آماده‌سازی است", Toast.LENGTH_SHORT).show()
                    })
                }
            }
            "نقشه و شماتیک برد" -> {
                body.addView(infoCard("کتابخانه شماتیک", "نقشه‌ها باید بر اساس برند، مدل و شماره برد دسته‌بندی و تأیید شوند."))
                body.addView(warning("از اتصال‌کوتاه‌کردن پایه‌ها یا اعمال ولتاژ آزمایشی بدون نقشه معتبر خودداری کنید."))
            }
            "آموزش تصویری تعمیرات" -> {
                listOf("اصول ایمنی پیش از سرویس", "شناخت قطعات پکیج دیواری", "روش صحیح اندازه‌گیری", "عیب‌یابی برد الکترونیکی").forEach {
                    body.addView(optionCard(it, "محتوای آموزشی در حال تولید") {
                        Toast.makeText(this, "این آموزش هنوز منتشر نشده است", Toast.LENGTH_SHORT).show()
                    })
                }
            }
            "ابزارهای محاسباتی" -> {
                body.addView(infoCard("ابزارهای فنی", "ماشین‌حساب‌های اندازه‌گیری و محاسبات تخصصی در نسخه‌های بعدی اضافه می‌شوند."))
                listOf("محاسبه تبدیل واحدها", "محاسبه مقاومت و ولتاژ", "ثبت مقادیر اندازه‌گیری").forEach {
                    body.addView(optionCard(it, "ابزار در حال توسعه") {})
                }
            }
            "سوابق تعمیرات" -> body.addView(infoCard("هنوز گزارشی ثبت نشده است", "پس از فعال‌شدن فرم ثبت سرویس، گزارش تعمیرات خود را اینجا ذخیره می‌کنید."))
            "علاقه‌مندی‌ها" -> body.addView(infoCard("فهرست علاقه‌مندی‌ها خالی است", "راهنماها و آموزش‌های منتخب شما در این قسمت نمایش داده می‌شوند."))
            "پروفایل و اشتراک" -> {
                body.addView(infoCard("حساب کاربری", "مدیریت اطلاعات کاربر و وضعیت اشتراک در این بخش قرار می‌گیرد."))
                body.addView(warning("امکانات اشتراک و پرداخت هنوز فعال نشده‌اند."))
            }
        }
        body.addView(actionButton("بازگشت به صفحه اصلی") { showHome() })
        scroll.addView(body)
        root.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
    }

    private fun loadErrorEntries(): List<org.json.JSONObject> {
        return try {
            val json = assets.open("error_codes.fa.json").bufferedReader(Charsets.UTF_8).use { it.readText() }
            val entries = org.json.JSONObject(json).getJSONArray("entries")
            (0 until entries.length()).map { entries.getJSONObject(it) }
        } catch (_: Exception) { emptyList() }
    }

    private fun showBrandModels(brand: String) {
        root.removeAllViews()
        root.addView(header("مدل‌های " + brand, "انتخاب مدل برای مشاهده کدهای ثبت‌شده", true))
        val body = column(14)
        val entries = loadErrorEntries().filter { it.optString("brand") == brand }
        val models = entries.flatMap { item ->
            val a = item.optJSONArray("compatible_models")
            if (a == null) emptyList() else (0 until a.length()).map { a.optString(it) }
        }.distinct().sorted()
        models.forEach { model ->
            val count = entries.count { item ->
                val a = item.optJSONArray("compatible_models")
                a != null && (0 until a.length()).any { a.optString(it) == model }
            }
            body.addView(optionCard(model, "$count کد خطای مرتبط") { showModelErrors(brand, model) })
        }
        if (models.isEmpty()) body.addView(infoCard("مدلی ثبت نشده", "برای این برند هنوز مدل سازگار در بانک اطلاعات وارد نشده است."))
        body.addView(actionButton("بازگشت به برندها") { showSection("انتخاب برند و مدل پکیج") })
        val scroll = ScrollView(this); scroll.addView(body)
        root.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
    }

    private fun showModelErrors(brand: String, model: String) {
        root.removeAllViews()
        root.addView(header(model, "$brand • کدهای ثبت‌شده", true))
        val body = column(12)
        val entries = loadErrorEntries().filter { item ->
            if (item.optString("brand") != brand) false else {
                val a = item.optJSONArray("compatible_models")
                a != null && (0 until a.length()).any { a.optString(it) == model }
            }
        }
        entries.forEach { item ->
            body.addView(infoCard(item.optString("code"), item.optString("summary")))
            body.addView(text(item.optString("solution"), 12, muted, false))
            body.addView(text("منبع: " + item.optString("source"), 10, muted, false))
            body.addView(warning(item.optString("safety")))
        }
        if (entries.isEmpty()) body.addView(infoCard("کدی ثبت نشده", "برای این مدل هنوز کد خطای مستندی در بانک وجود ندارد."))
        body.addView(actionButton("بازگشت به مدل‌ها") { showBrandModels(brand) })
        val scroll = ScrollView(this); scroll.addView(body)
        root.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
    }

    private fun showDiagnosticGuide(symptom: String) {
        root.removeAllViews()
        root.addView(header(symptom, "مراحل بررسی اولیه", true))
        val body = column(14)
        val steps = when (symptom) {
            "دستگاه روشن نمی‌شود" -> listOf("نمایشگر و چراغ‌های دستگاه را بررسی و وضعیت را ثبت کنید.", "وجود برق ورودی و وضعیت کلید اصلی را فقط از بیرون دستگاه بررسی کنید.", "فشار مدار را از روی گیج بخوانید و با محدوده درج‌شده در دفترچه همان مدل مقایسه کنید.", "اگر فیوز می‌پرد، بوی سوختگی وجود دارد یا دستگاه آثار آب‌خوردگی دارد، روشن‌سازی مجدد نکنید.")
            "آب گرم مصرفی مشکل دارد" -> listOf("مشخص کنید آب گرم کاملاً قطع است یا دما نوسان دارد.", "بررسی کنید مشکل در همه شیرهای آب گرم وجود دارد یا فقط یک شیر.", "کد خطا و فشار مدار را ثبت کنید.", "بررسی فلومتر، NTC، شیر سه‌راهه و مبدل به مدل و نقشه سرویس نیاز دارد.")
            "رادیاتورها گرم نمی‌شوند" -> listOf("بررسی کنید دستگاه درخواست گرمایش را نشان می‌دهد یا خیر.", "دمای تنظیمی و فشار نمایش‌داده‌شده را ثبت کنید.", "مشخص کنید همه رادیاتورها سردند یا فقط برخی از آن‌ها.", "بررسی پمپ، هواگرفتگی و شیرهای مدار باید طبق دستورالعمل همان مدل انجام شود.")
            "فشار مدار افت می‌کند" -> listOf("فشار را در حالت سرد ثبت و پس از چند ساعت دوباره مقایسه کنید.", "بدون بازکردن قاب، اطراف رادیاتورها، اتصالات قابل مشاهده و زیر دستگاه را از نظر رطوبت بررسی کنید.", "اگر فشار مرتب افت می‌کند، شیر پرکن را باز رها نکنید و علت نشتی یا ایراد منبع انبساط را بررسی تخصصی کنید.", "مدار داغ را تخلیه یا باز نکنید.")
            else -> listOf("دستگاه را خاموش کنید و محل صدا یا نشتی را از بیرون مشخص کنید.", "در صورت نشتی آب، خطر رسیدن آب به قطعات برقی را جدی بگیرید.", "در صورت بوی گاز، از کلید برق و شعله استفاده نکنید؛ محل را ترک و با امداد گاز تماس بگیرید.", "برای صدای پمپ، فن یا جوشش، بررسی تخصصی و تطبیق با مدل لازم است.")
        }
        steps.forEachIndexed { index, step -> body.addView(infoCard("مرحله " + (index + 1), step)) }
        body.addView(warning("هرگز پرشرسوئیچ، ترموستات حدی، سنسور دود یا حفاظت شعله را پل نزنید."))
        body.addView(actionButton("بازگشت به عیب‌یابی") { showSection("عیب‌یابی هوشمند") })
        val scroll = ScrollView(this); scroll.addView(body)
        root.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
    }

    private fun searchErrorDatabase(query: String): List<org.json.JSONObject> {
        return try {
            val json = assets.open("error_codes.fa.json").bufferedReader(Charsets.UTF_8).use { it.readText() }
            val entries = org.json.JSONObject(json).getJSONArray("entries")
            val normalized = query.trim().uppercase()
            val found = mutableListOf<org.json.JSONObject>()
            for (i in 0 until entries.length()) {
                val item = entries.getJSONObject(i)
                val code = item.optString("code").uppercase()
                if (code.split("/").any { it.trim() == normalized } || code == normalized) found.add(item)
            }
            found
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun sectionIntro(title: String): String = when (title) {
        "جستجوی کد خطا" -> "کد خطا را دقیقاً مطابق نمایشگر دستگاه وارد کنید. نتیجه فقط پس از تکمیل بانک اطلاعات معتبر نمایش داده خواهد شد."
        "انتخاب برند و مدل پکیج" -> "ابتدا برند دستگاه را انتخاب کنید؛ سپس مدل دقیق را مشخص کنید تا اطلاعات اشتباه نمایش داده نشود."
        "عیب‌یابی هوشمند" -> "به پرسش‌ها پاسخ دهید تا مسیر بررسی اولیه مشخص شود. پیش از هر اقدام، دستگاه را از نظر ایمنی بررسی کنید."
        else -> "راهنمای تخصصی این بخش به‌صورت مرحله‌ای تکمیل می‌شود. اطلاعات فنی بدون منبع معتبر به‌عنوان دستور تعمیر ارائه نخواهد شد."
    }

    private fun header(title: String, subtitle: String, back: Boolean): View {
        val box = column(5).apply {
            setPadding(20, 22, 20, 20)
            setBackgroundColor(navy)
        }
        if (back) {
            box.addView(TextView(this).apply {
                text = "‹  بازگشت"
                textSize = 13f
                setTextColor(gold)
                gravity = Gravity.RIGHT
                setPadding(0, 0, 0, 8)
                setOnClickListener { showHome() }
            })
        }
        box.addView(text(title, 22, ink, true))
        box.addView(text(subtitle, 12, gold, false))
        return box
    }

    private fun optionCard(title: String, subtitle: String, click: () -> Unit): View {
        val box = column(5).apply {
            setPadding(16, 14, 16, 14)
            background = rounded(white, 13, gold, 1)
            isClickable = true
            isFocusable = true
            setOnClickListener { click() }
            addView(text(title, 14, ink, true))
            addView(text(subtitle, 11, muted, false))
        }
        return box
    }

    private fun infoCard(title: String, detail: String): View {
        val box = column(8).apply {
            setPadding(18, 18, 18, 18)
            background = rounded(white, 14, gold, 1)
            addView(text("✦", 24, gold, true))
            addView(text(title, 16, ink, true))
            addView(text(detail, 12, muted, false))
        }
        return box
    }

    private fun warning(message: String): View {
        val box = TextView(this).apply {
            text = message
            textSize = 12f
            setTextColor(gold)
            setPadding(14, 13, 14, 13)
            background = rounded(Color.rgb(48, 37, 25), 12, gold, 1)
            textDirection = View.TEXT_DIRECTION_RTL
            gravity = Gravity.RIGHT
        }
        return box
    }

    private fun actionButton(title: String, click: () -> Unit): View {
        return Button(this).apply {
            text = title
            textSize = 14f
            setTextColor(navy)
            background = rounded(blue, 12)
            isAllCaps = false
            setOnClickListener { click() }
        }
    }

    private fun column(spacing: Int): LinearLayout = LinearLayout(this).apply {
        orientation = LinearLayout.VERTICAL
        layoutDirection = View.LAYOUT_DIRECTION_RTL
        gravity = Gravity.RIGHT
        setPadding(16, spacing, 16, 22)
    }

    private fun text(value: String, size: Int, color: Int, bold: Boolean): TextView =
        TextView(this).apply {
            text = value
            textSize = size.toFloat()
            setTextColor(color)
            gravity = Gravity.RIGHT
            typeface = if (bold) Typeface.DEFAULT_BOLD else Typeface.DEFAULT
            textDirection = View.TEXT_DIRECTION_RTL
        }

    private fun rounded(color: Int, radius: Int, stroke: Int? = null, strokeWidth: Int = 0): GradientDrawable =
        GradientDrawable().apply {
            setColor(color)
            cornerRadius = radius.toFloat()
            if (stroke != null) setStroke(strokeWidth, stroke)
        }
}