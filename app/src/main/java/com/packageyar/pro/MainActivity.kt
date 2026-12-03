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
        root.addView(
            PremiumHome.build(this) { selectedSection -> showSection(selectedSection) },
            LinearLayout.LayoutParams(-1, -1)
        )
    }

    private fun showSection(title: String) {
        root.removeAllViews()
        root.addView(header(title, "پکیج‌یار هوشمند", true))
        val scroll = ScrollView(this)
        val body = column(16)
        body.addView(sectionIntroCard(title, sectionIntro(title)))
        when (title) {
            "جستجوی کد خطا" -> {
                body.addView(text("کد خطا را وارد کنید", 14, ink, true))
                val input = EditText(this).apply {
                    setTextColor(Color.WHITE)
                    setHintTextColor(Color.rgb(174, 190, 211))
                    textCursorDrawable = null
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
                            val models = (item.optJSONArray("compatible_models") ?: item.optJSONArray("models"))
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
                            val verificationLabel = if (item.optString("status").startsWith("verified")) "تأییدشده" else "نیازمند تطبیق با دفترچه مدل"
                            resultBox.addView(text("وضعیت داده: $verificationLabel", 11, muted, false))
                        }
                    }
                    body.addView(resultBox)
                })
            }
            "انتخاب برند و مدل پکیج" -> {
                body.addView(text("برندهای دارای اطلاعات ثبت‌شده", 16, ink, true))
                val entries = loadErrorEntries()
                val brands = loadBrandCatalog()
                if (brands.isEmpty()) {
                    body.addView(warning("فهرست برندها بارگذاری نشد؛ فایل brands_models.fa.json را بررسی کنید."))
                } else {
                    brands.forEach { item ->
                        val brand = item.optString("name")
                        val count = entries.count { it.optString("brand") == brand }
                        val modelCount = item.optJSONArray("models")?.length() ?: 0
                        body.addView(optionCard(brand, "$modelCount مدل در فهرست • $count کد خطای ثبت‌شده") { showBrandModels(brand) })
                    }
                }
                body.addView(infoCard("راهنمای اعتبار اطلاعات", "وجود نام برند یا مدل به معنی وجود بانک خطای کامل نیست. فقط کدهای دارای منبع در نتایج نمایش داده می‌شوند."))
            }
            "عیب‌یابی هوشمند" -> {
                body.addView(text("نشانه اصلی دستگاه را انتخاب کنید", 15, ink, true))
                listOf("دستگاه روشن نمی‌شود", "آب گرم مصرفی مشکل دارد", "رادیاتورها گرم نمی‌شوند", "فشار مدار افت می‌کند", "صدای غیرعادی یا نشتی مشاهده می‌شود").forEach { symptom ->
                    body.addView(optionCard(symptom, "مشاهده مراحل بررسی اولیه") { showDiagnosticGuide(symptom) })
                }
                body.addView(warning("این راهنما فقط بررسی اولیه است. بازکردن محفظه احتراق، کار با گاز و اندازه‌گیری برق شهر باید توسط تکنسین صلاحیت‌دار انجام شود."))
            }
            "راهنمای تعمیر قطعات" -> {
                val guides = loadRepairGuides()
                val brands = guides.map { it.optString("brand") }.distinct()
                brands.forEach { brand ->
                    body.addView(text(brand, 15, gold, true))
                    guides.filter { it.optString("brand") == brand }.forEach { guide ->
                        body.addView(optionCard(guide.optString("title"), guide.optString("category") + " • " + guide.optString("summary").take(90)) {
                            showRepairGuide(guide)
                        })
                    }
                }
                if (guides.isEmpty()) body.addView(warning("بانک راهنمای تعمیر قطعات بارگذاری نشد."))
            }
            "نقشه و شماتیک برد" -> {
                val guides = loadRepairGuides().filter { it.optString("category") == "تعمیر برد" }
                guides.forEach { guide ->
                    body.addView(optionCard(guide.optString("title"), guide.optString("summary").take(110)) { showRepairGuide(guide) })
                }
                body.addView(infoCard("وضعیت نقشه‌ها", "فایل آموزشی فعلی، بلوک‌بندی عمومی برد و توضیحات آموزشی دارد؛ هنوز شماتیک اختصاصی با شماره برد مشخص در بانک ثبت نشده است."))
                body.addView(warning("نقشه بلوکی جایگزین شماتیک اختصاصی نیست. کار روی بخش اولیه برق شهر و خازن‌ها فقط برای تعمیرکار آموزش‌دیده و با تجهیزات ایمن مجاز است."))
            }
            "آموزش تصویری تعمیرات" -> {
                loadRepairGuides().filter { it.optString("category") == "تعمیر برد" || it.optString("category") == "شناخت دستگاه" }.forEach { guide ->
                    body.addView(optionCard(guide.optString("title"), guide.optString("summary").take(110)) { showRepairGuide(guide) })
                }
                body.addView(infoCard("منابع تصویری", "تصاویر و نقشه‌های صفحات PDF در حال دسته‌بندی هستند؛ این نسخه فعلاً محتوای متنی استخراج‌شده را نمایش می‌دهد."))
            }
            "ابزارهای محاسباتی" -> {
                body.addView(infoCard("ماشین‌حساب قانون اهم", "با واردکردن ولتاژ و جریان، مقاومت و توان تقریبی را محاسبه کنید. فقط برای مدار کم‌ولتاژِ جداشده از برق شهر و اندازه‌گیری معتبر استفاده شود."))
                val voltageInput = EditText(this).apply {
                    setTextColor(Color.WHITE)
                    setHintTextColor(Color.rgb(174, 190, 211))
                    textCursorDrawable = null
                    hint = "ولتاژ بر حسب ولت (V)"
                    inputType = android.text.InputType.TYPE_CLASS_NUMBER or android.text.InputType.TYPE_NUMBER_FLAG_DECIMAL
                    textSize = 14f
                    isSingleLine = true
                    setPadding(14, 12, 14, 12)
                    background = rounded(white, 12, gold, 1)
                }
                val currentInput = EditText(this).apply {
                    setTextColor(Color.WHITE)
                    setHintTextColor(Color.rgb(174, 190, 211))
                    textCursorDrawable = null
                    hint = "جریان بر حسب آمپر (A)"
                    inputType = android.text.InputType.TYPE_CLASS_NUMBER or android.text.InputType.TYPE_NUMBER_FLAG_DECIMAL
                    textSize = 14f
                    isSingleLine = true
                    setPadding(14, 12, 14, 12)
                    background = rounded(white, 12, gold, 1)
                }
                body.addView(voltageInput)
                body.addView(currentInput)
                body.addView(actionButton("محاسبه مقاومت و توان") {
                    val v = voltageInput.text.toString().toDoubleOrNull()
                    val i = currentInput.text.toString().toDoubleOrNull()
                    body.findViewWithTag<View>("ohm_result")?.let { body.removeView(it) }
                    val result = column(8).apply { tag = "ohm_result" }
                    if (v == null || i == null || v <= 0.0 || i <= 0.0) {
                        result.addView(warning("ولتاژ و جریان باید عددی بزرگ‌تر از صفر باشند."))
                    } else {
                        result.addView(infoCard("مقاومت محاسبه‌شده", String.format(java.util.Locale.US, "%.3f Ω", v / i)))
                        result.addView(infoCard("توان محاسبه‌شده", String.format(java.util.Locale.US, "%.3f W", v * i)))
                        result.addView(text("فرمول‌ها: R = V ÷ I   و   P = V × I", 12, muted, false))
                    }
                    body.addView(result)
                })
                body.addView(infoCard("تبدیل فشار", "هر ۱ bar برابر ۱۰۰ kPa است."))
                val barInput = EditText(this).apply {
                    setTextColor(Color.WHITE)
                    setHintTextColor(Color.rgb(174, 190, 211))
                    textCursorDrawable = null
                    hint = "فشار بر حسب bar"
                    inputType = android.text.InputType.TYPE_CLASS_NUMBER or android.text.InputType.TYPE_NUMBER_FLAG_DECIMAL
                    textSize = 14f
                    isSingleLine = true
                    setPadding(14, 12, 14, 12)
                    background = rounded(white, 12, gold, 1)
                }
                body.addView(barInput)
                body.addView(actionButton("تبدیل به kPa") {
                    val value = barInput.text.toString().toDoubleOrNull()
                    body.findViewWithTag<View>("pressure_result")?.let { body.removeView(it) }
                    val resultView: View = if (value == null || value < 0.0) warning("فشار معتبر وارد کنید.") else infoCard("نتیجه", String.format(java.util.Locale.US, "%.2f kPa", value * 100.0))
                    body.addView(LinearLayout(this).apply { tag = "pressure_result"; addView(resultView) })
                })
                body.addView(warning("هشدار ایمنی: این ماشین‌حساب مجوز اندازه‌گیری روی برد روشن یا برق شهر نیست. محاسبات، جایگزین نقشه و دستورالعمل سازنده نمی‌شوند."))
            }
            "سوابق تعمیرات" -> {
                body.addView(infoCard("تاریخچه بازدید راهنماها", "راهنماهایی که در این دستگاه باز کرده‌اید، به‌صورت محلی نگهداری می‌شوند."))
                val ids = getHistoryIds()
                val guides = loadRepairGuides().filter { ids.contains(it.optString("id")) }
                guides.forEach { guide ->
                    body.addView(optionCard(guide.optString("title"), guide.optString("brand") + " • " + guide.optString("category")) { showRepairGuide(guide) })
                }
                if (guides.isEmpty()) body.addView(infoCard("تاریخچه خالی است", "با بازکردن راهنماهای تعمیر، آخرین موارد اینجا ثبت می‌شوند."))
                body.addView(actionButton("پاک‌کردن تاریخچه") {
                    getSharedPreferences("packageyar_local", MODE_PRIVATE).edit().remove("history_ids").apply()
                    showSection("سوابق تعمیرات")
                })
            }
            "علاقه‌مندی‌ها" -> {
                body.addView(infoCard("راهنماهای ذخیره‌شده", "موارد منتخب شما روی همین گوشی ذخیره می‌شوند و بدون اینترنت در دسترس هستند."))
                val ids = getFavoriteIds()
                val guides = loadRepairGuides().filter { ids.contains(it.optString("id")) }
                guides.forEach { guide ->
                    body.addView(optionCard(guide.optString("title"), guide.optString("brand") + " • " + guide.optString("category")) { showRepairGuide(guide) })
                }
                if (guides.isEmpty()) body.addView(infoCard("فهرست خالی است", "از داخل هر راهنما دکمه افزودن به علاقه‌مندی‌ها را بزنید."))
            }
            "پروفایل و اشتراک" -> {
                val prefs = getSharedPreferences("packageyar_local", MODE_PRIVATE)
                body.addView(infoCard("پروفایل تعمیرکار", "اطلاعات زیر فقط روی همین گوشی ذخیره می‌شود و برای استفاده آفلاین در دسترس است."))
                val nameInput = EditText(this).apply {
                    setTextColor(Color.WHITE)
                    setHintTextColor(Color.rgb(174, 190, 211))
                    textCursorDrawable = null
                    hint = "نام و نام خانوادگی"
                    setText(prefs.getString("profile_name", ""))
                    textSize = 14f
                    isSingleLine = true
                    setPadding(14, 12, 14, 12)
                    background = rounded(white, 12, gold, 1)
                }
                val phoneInput = EditText(this).apply {
                    setTextColor(Color.WHITE)
                    setHintTextColor(Color.rgb(174, 190, 211))
                    textCursorDrawable = null
                    hint = "شماره تماس (اختیاری)"
                    setText(prefs.getString("profile_phone", ""))
                    inputType = android.text.InputType.TYPE_CLASS_PHONE
                    textSize = 14f
                    isSingleLine = true
                    setPadding(14, 12, 14, 12)
                    background = rounded(white, 12, gold, 1)
                }
                body.addView(nameInput)
                body.addView(phoneInput)
                body.addView(actionButton("ذخیره اطلاعات پروفایل") {
                    prefs.edit()
                        .putString("profile_name", nameInput.text.toString().trim())
                        .putString("profile_phone", phoneInput.text.toString().trim())
                        .apply()
                    Toast.makeText(this, "اطلاعات پروفایل روی دستگاه ذخیره شد.", Toast.LENGTH_SHORT).show()
                })
                body.addView(infoCard("وضعیت اشتراک", "نسخه فعلی: آزمایشی و آفلاین"))
                body.addView(warning("پرداخت، فعال‌سازی اشتراک و همگام‌سازی حساب هنوز به سرور متصل نیستند؛ در این نسخه هیچ پرداخت یا اشتراک فعالی ادعا نمی‌شود."))
            }
        }
        body.addView(actionButton("بازگشت به صفحه اصلی") { showHome() })
        scroll.addView(body)
        root.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
    }

    private fun getFavoriteIds(): Set<String> =
        getSharedPreferences("packageyar_local", MODE_PRIVATE).getStringSet("favorite_ids", emptySet())?.toSet() ?: emptySet()

    private fun getHistoryIds(): List<String> =
        getSharedPreferences("packageyar_local", MODE_PRIVATE).getString("history_ids", "")
            ?.split("|")?.filter { it.isNotBlank() } ?: emptyList()

    private fun saveFavorite(id: String) {
        val ids = getFavoriteIds().toMutableSet()
        if (ids.contains(id)) ids.remove(id) else ids.add(id)
        getSharedPreferences("packageyar_local", MODE_PRIVATE).edit().putStringSet("favorite_ids", ids).apply()
    }

    private fun recordGuideHistory(id: String) {
        val ids = getHistoryIds().toMutableList()
        ids.remove(id)
        ids.add(0, id)
        getSharedPreferences("packageyar_local", MODE_PRIVATE).edit()
            .putString("history_ids", ids.take(30).joinToString("|")).apply()
    }

    private fun loadRepairGuides(): List<org.json.JSONObject> {
        return try {
            val json = assets.open("repair_guides.fa.json").bufferedReader(Charsets.UTF_8).use { it.readText() }
            val entries = org.json.JSONObject(json).getJSONArray("guides")
            (0 until entries.length()).map { entries.getJSONObject(it) }
        } catch (_: Exception) { emptyList() }
    }

    private fun showRepairGuide(guide: org.json.JSONObject) {
        recordGuideHistory(guide.optString("id"))
        root.removeAllViews()
        root.addView(header(guide.optString("title"), guide.optString("brand") + " • " + guide.optString("category"), true))
        val body = column(14)
        val guideId = guide.optString("id")
        val favoriteLabel = if (getFavoriteIds().contains(guideId)) "حذف از علاقه‌مندی‌ها" else "افزودن به علاقه‌مندی‌ها"
        body.addView(actionButton(favoriteLabel) {
            saveFavorite(guideId)
            showRepairGuide(guide)
        })
        body.addView(infoCard("خلاصه عملکرد و عیب", guide.optString("summary")))
        val symptoms = guide.optJSONArray("symptoms")
        if (symptoms != null) {
            body.addView(text("علائم مرتبط", 14, gold, true))
            for (i in 0 until symptoms.length()) body.addView(text("• " + symptoms.optString(i), 12, ink, false))
        }
        val models = guide.optJSONArray("models")
        if (models != null) body.addView(text("مدل‌های مرجع: " + (0 until models.length()).joinToString("، ") { models.optString(it) }, 11, muted, false))
        val steps = guide.optJSONArray("diagnostic_steps")
        if (steps != null) {
            body.addView(text("مراحل بررسی", 14, gold, true))
            for (i in 0 until steps.length()) body.addView(infoCard("مرحله " + (i + 1), steps.optString(i)))
        }
        body.addView(infoCard("راهنمای اقدام", guide.optString("repair_guidance")))
        body.addView(warning(guide.optString("safety")))
        body.addView(text("منبع: " + guide.optString("source"), 10, muted, false))
        body.addView(text("وضعیت داده: استخراج‌شده از منبع؛ تطبیق با مدل و نسخه قطعه الزامی است.", 10, muted, false))
        body.addView(actionButton("بازگشت به راهنماها") { showSection("راهنمای تعمیر قطعات") })
        val scroll = ScrollView(this); scroll.addView(body)
        root.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
    }

    private fun loadErrorEntries(): List<org.json.JSONObject> {
        return try {
            val json = assets.open("error_codes.fa.json").bufferedReader(Charsets.UTF_8).use { it.readText() }
            val entries = org.json.JSONObject(json).getJSONArray("entries")
            (0 until entries.length()).map { entries.getJSONObject(it) }
        } catch (_: Exception) { emptyList() }
    }

    private fun loadBrandCatalog(): List<org.json.JSONObject> {
        return try {
            val json = assets.open("database/brands_models.fa.json").bufferedReader(Charsets.UTF_8).use { it.readText() }
            val entries = org.json.JSONObject(json).getJSONArray("brands")
            (0 until entries.length()).map { entries.getJSONObject(it) }
        } catch (_: Exception) { emptyList() }
    }

    private fun showBrandModels(brand: String) {
        root.removeAllViews()
        root.addView(header("مدل‌های " + brand, "انتخاب مدل برای مشاهده کدهای ثبت‌شده", true))
        val body = column(14)
        val entries = loadErrorEntries().filter { it.optString("brand") == brand }
        val catalogModels = loadBrandCatalog().firstOrNull { it.optString("name") == brand }
            ?.optJSONArray("models")
        val models = ((if (catalogModels == null) emptyList() else
            (0 until catalogModels.length()).map { catalogModels.optString(it) }) +
            entries.flatMap { item ->
                val a = item.optJSONArray("compatible_models") ?: item.optJSONArray("models")
                if (a == null) emptyList() else (0 until a.length()).map { a.optString(it) }
            }).filter { it.isNotBlank() }.distinct().sorted()
        val note = loadBrandCatalog().firstOrNull { it.optString("name") == brand }?.optString("note").orEmpty()
        if (note.isNotBlank()) body.addView(infoCard("نکته تطبیق مدل", note))
        models.forEach { model ->
            val count = entries.count { item ->
                val a = item.optJSONArray("compatible_models") ?: item.optJSONArray("models")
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
                val a = item.optJSONArray("compatible_models") ?: item.optJSONArray("models")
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
            val normalized = normalizeSearchCode(query)
            val found = mutableListOf<org.json.JSONObject>()
            for (i in 0 until entries.length()) {
                val item = entries.getJSONObject(i)
                val code = normalizeSearchCode(item.optString("code"))
                val variants = code.split("/", ",", "،", "|").map { normalizeSearchCode(it) }.filter { it.isNotBlank() }
                if (normalized.isNotBlank() && (variants.any { it == normalized } || code == normalized)) found.add(item)
            }
            found
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun normalizeSearchCode(value: String): String {
        val persian = "۰۱۲۳۴۵۶۷۸۹"
        val arabic = "٠١٢٣٤٥٦٧٨٩"
        return value.trim().map { ch ->
            when {
                ch in persian -> ('0'.code + persian.indexOf(ch)).toChar()
                ch in arabic -> ('0'.code + arabic.indexOf(ch)).toChar()
                ch == 'ك' -> 'ک'
                ch == 'ي' -> 'ی'
                else -> ch
            }
        }.joinToString("").uppercase().replace(" ", "").replace("-", "")
    }

    private fun sectionIntro(title: String): String = when (title) {
        "جستجوی کد خطا" -> "کد خطا را دقیقاً مطابق نمایشگر دستگاه وارد کنید. نتیجه فقط پس از تکمیل بانک اطلاعات معتبر نمایش داده خواهد شد."
        "انتخاب برند و مدل پکیج" -> "ابتدا برند دستگاه را انتخاب کنید؛ سپس مدل دقیق را مشخص کنید تا اطلاعات اشتباه نمایش داده نشود."
        "عیب‌یابی هوشمند" -> "به پرسش‌ها پاسخ دهید تا مسیر بررسی اولیه مشخص شود. پیش از هر اقدام، دستگاه را از نظر ایمنی بررسی کنید."
        else -> "راهنمای تخصصی این بخش به‌صورت مرحله‌ای تکمیل می‌شود. اطلاعات فنی بدون منبع معتبر به‌عنوان دستور تعمیر ارائه نخواهد شد."
    }

    private fun sectionIntroCard(title: String, detail: String): View {
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(18, 17, 18, 17)
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(31, 54, 83), Color.rgb(17, 32, 54))).apply {
                cornerRadius = 20f
                setStroke(1, Color.rgb(183, 142, 69))
            }
            elevation = 3f
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = 14 }
        }
        box.addView(text("راهنمای بخش", 10, gold, true))
        box.addView(text(title, 17, Color.WHITE, true).apply { setPadding(0, 5, 0, 7) })
        box.addView(text(detail, 12, Color.rgb(211, 221, 235), false))
        return box
    }

    private fun header(title: String, subtitle: String, back: Boolean): View {
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(20, 17, 20, 22)
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(35, 62, 96), Color.rgb(11, 25, 46))).apply {
                cornerRadii = floatArrayOf(0f,0f,0f,0f,26f,26f,26f,26f)
                setStroke(0, Color.TRANSPARENT)
            }
            elevation = 7f
        }
        val brandLine = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            gravity = Gravity.CENTER_VERTICAL
        }
        brandLine.addView(text("P", 21, navy, true).apply {
            gravity = Gravity.CENTER
            background = rounded(gold, 13)
        }, LinearLayout.LayoutParams(42, 42))
        brandLine.addView(text("PackageYar PRO", 14, Color.WHITE, true).apply {
            setPadding(11, 0, 0, 0)
            gravity = Gravity.CENTER_VERTICAL
        }, LinearLayout.LayoutParams(0, 42, 1f))
        brandLine.addView(text("نسخه تخصصی", 9, gold, true).apply {
            gravity = Gravity.CENTER
            setPadding(10, 7, 10, 7)
            background = rounded(Color.rgb(24, 42, 66), 18, gold, 1)
        })
        box.addView(brandLine)
        if (back) {
            box.addView(TextView(this).apply {
                text = "‹   بازگشت به خانه"
                textSize = 12f
                typeface = Typeface.DEFAULT_BOLD
                setTextColor(gold)
                gravity = Gravity.RIGHT or Gravity.CENTER_VERTICAL
                setPadding(0, 15, 0, 3)
                setOnClickListener { showHome() }
            })
        }
        box.addView(text(title, 23, Color.WHITE, true).apply { setPadding(0, 12, 0, 0) })
        box.addView(text(subtitle, 11, Color.rgb(218, 190, 132), false).apply { setPadding(0, 5, 0, 0) })
        return box
    }

    private fun optionCard(title: String, subtitle: String, click: () -> Unit): View {
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(15, 15, 15, 15)
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(34, 57, 86), Color.rgb(16, 31, 53))).apply {
                cornerRadius = 20f
                setStroke(1, Color.rgb(133, 105, 61))
            }
            elevation = 4f
            isClickable = true
            isFocusable = true
            setOnClickListener { click() }
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = 11 }
        }
        box.addView(TextView(this).apply {
            text = "✦"
            textSize = 21f
            gravity = Gravity.CENTER
            setTextColor(gold)
            background = rounded(Color.rgb(12, 26, 46), 13, gold, 1)
        }, LinearLayout.LayoutParams(46, 46))
        val labels = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(13, 0, 0, 0)
            addView(text(title, 14, Color.WHITE, true))
            addView(text(subtitle, 11, Color.rgb(190, 203, 222), false).apply { setPadding(0, 5, 0, 0) })
        }
        box.addView(labels, LinearLayout.LayoutParams(0, -2, 1f))
        box.addView(text("‹", 27, gold, true))
        return box
    }

    private fun infoCard(title: String, detail: String): View {
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(18, 17, 18, 17)
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(30, 51, 78), Color.rgb(14, 28, 49))).apply {
                cornerRadius = 19f
                setStroke(1, Color.rgb(104, 91, 67))
            }
            elevation = 3f
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = 10 }
        }
        box.addView(text("✦  اطلاعات فنی", 10, gold, true))
        box.addView(text(title, 15, Color.WHITE, true).apply { setPadding(0, 7, 0, 7) })
        box.addView(text(detail, 12, Color.rgb(207, 218, 233), false))
        return box
    }

    private fun warning(message: String): View {
        return TextView(this).apply {
            text = "⚠  $message"
            textSize = 12f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.rgb(255, 218, 151))
            setPadding(16, 15, 16, 15)
            background = GradientDrawable(GradientDrawable.Orientation.LEFT_RIGHT,
                intArrayOf(Color.rgb(75, 49, 28), Color.rgb(43, 35, 31))).apply {
                cornerRadius = 17f
                setStroke(1, Color.rgb(192, 139, 62))
            }
            textDirection = View.TEXT_DIRECTION_RTL
            gravity = Gravity.RIGHT or Gravity.CENTER_VERTICAL
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = 11 }
        }
    }

    private fun actionButton(title: String, click: () -> Unit): View {
        return Button(this).apply {
            text = title
            textSize = 14f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.rgb(19, 31, 49))
            background = GradientDrawable(GradientDrawable.Orientation.LEFT_RIGHT,
                intArrayOf(Color.rgb(255, 215, 132), Color.rgb(211, 157, 63))).apply {
                cornerRadius = 15f
                setStroke(1, Color.rgb(255, 226, 165))
            }
            isAllCaps = false
            minimumHeight = 52
            elevation = 3f
            setOnClickListener { click() }
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply { topMargin = 5; bottomMargin = 9 }
        }
    }

    private fun column(spacing: Int): LinearLayout = LinearLayout(this).apply {
        orientation = LinearLayout.VERTICAL
        layoutDirection = View.LAYOUT_DIRECTION_RTL
        gravity = Gravity.RIGHT
        setPadding(18, spacing + 5, 18, 28)
    }

    private fun text(value: String, size: Int, color: Int, bold: Boolean): TextView =
        TextView(this).apply {
            text = value
            textSize = size.toFloat()
            setTextColor(color)
            gravity = Gravity.RIGHT
            typeface = if (bold) Typeface.DEFAULT_BOLD else Typeface.DEFAULT
            textDirection = View.TEXT_DIRECTION_RTL
            includeFontPadding = true
            setLineSpacing(2f, 1.05f)
        }

    private fun rounded(color: Int, radius: Int, stroke: Int? = null, strokeWidth: Int = 0): GradientDrawable =
        GradientDrawable().apply {
            setColor(color)
            cornerRadius = radius.toFloat()
            if (stroke != null) setStroke(strokeWidth, stroke)
        }
}