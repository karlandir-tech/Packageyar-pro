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
        if (getSharedPreferences("packageyar_profile", MODE_PRIVATE).getBoolean("profile_complete", false)) {
            showHome()
        } else {
            showWelcome()
        }
    }

    private var pendingPhone: String = ""

    private fun dp(value: Int): Int = (value * resources.displayMetrics.density + 0.5f).toInt()

    private fun authPage(): LinearLayout {
        return LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(24), dp(28), dp(24), dp(30))
            setBackgroundColor(pale)
        }
    }

    private fun authLogo(page: LinearLayout, title: String, subtitle: String) {
        page.addView(View(this), LinearLayout.LayoutParams(1, dp(18)))
        val emblem = TextView(this).apply {
            text = "♨"
            textSize = 42f
            gravity = Gravity.CENTER
            setTextColor(gold)
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(37, 58, 84), Color.rgb(17, 31, 51))).apply {
                cornerRadius = dp(30).toFloat()
                setStroke(dp(2), gold)
            }
            elevation = dp(7).toFloat()
        }
        page.addView(emblem, LinearLayout.LayoutParams(dp(104), dp(104)).apply { bottomMargin = dp(22) })
        page.addView(text(title, 25, ink, true).apply {
            gravity = Gravity.CENTER
            textSize = 25f
            setPadding(0, 0, 0, dp(4))
        })
        page.addView(text(subtitle, 14, muted, false).apply {
            gravity = Gravity.CENTER
            setPadding(dp(8), dp(7), dp(8), dp(28))
        })
    }

    private fun authField(hintText: String, numeric: Boolean = false): EditText {
        return EditText(this).apply {
            hint = hintText
            textSize = 17f
            setTextColor(Color.WHITE)
            setHintTextColor(Color.rgb(166, 180, 201))
            if (numeric) inputType = android.text.InputType.TYPE_CLASS_NUMBER
            isSingleLine = true
            gravity = Gravity.RIGHT or Gravity.CENTER_VERTICAL
            textDirection = View.TEXT_DIRECTION_RTL
            setPadding(dp(20), dp(16), dp(20), dp(16))
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(28, 46, 70), Color.rgb(19, 34, 55))).apply {
                cornerRadius = dp(17).toFloat()
                setStroke(dp(1), Color.rgb(104, 126, 153))
            }
            layoutParams = LinearLayout.LayoutParams(-1, dp(66)).apply { bottomMargin = dp(17) }
            minHeight = dp(66)
        }
    }

    private fun showWelcome() {
        root.removeAllViews()
        val page = authPage()
        authLogo(page, "پکیج‌یار هوشمند", "دستیار تخصصی تعمیرکاران پکیج")
        page.addView(actionButton("ورود با شماره موبایل") { showPhoneLogin() })
        page.addView(secondaryAuthButton("ساخت حساب کاربری") { showPhoneLogin() })
        page.addView(text("نسخه آزمایشی آفلاین • بدون نیاز به اینترنت", 10, muted, false).apply {
            gravity = Gravity.CENTER
            setPadding(0, 18, 0, 0)
        })
        page.addView(text("با ادامه، وارد محیط آزمایشی برنامه می‌شوید.", 10, muted, false).apply {
            gravity = Gravity.CENTER
            setPadding(0, 8, 0, 0)
        })
        root.addView(ScrollView(this).apply { addView(page) }, LinearLayout.LayoutParams(-1, -1))
    }

    private fun showPhoneLogin() {
        root.removeAllViews()
        val page = authPage()
        authLogo(page, "ورود به پکیج‌یار", "شماره موبایل خود را وارد کنید")
        val phone = authField("مثلاً 09123456789", true)
        page.addView(phone)
        page.addView(actionButton("ادامه") {
            val value = phone.text.toString().filter { it.isDigit() }
            if (value.length !in 10..11) {
                Toast.makeText(this, "شماره موبایل را صحیح وارد کنید.", Toast.LENGTH_SHORT).show()
            } else {
                pendingPhone = value
                showOtpScreen()
            }
        })
        page.addView(secondaryAuthButton("بازگشت") { showWelcome() })
        page.addView(warning("ارسال پیامک در این نسخه هنوز به سرویس پیامکی متصل نیست؛ مرحله بعد صرفاً برای آزمایش رابط کاربری است."))
        root.addView(ScrollView(this).apply { addView(page) }, LinearLayout.LayoutParams(-1, -1))
    }

    private fun showOtpScreen() {
        root.removeAllViews()
        val page = authPage()
        authLogo(page, "کد تأیید", "کد شش‌رقمی را وارد کنید")
        page.addView(text("شماره ثبت‌شده: $pendingPhone", 12, muted, false).apply {
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 18)
        })
        val code = authField("کد آزمایشی: 123456", true)
        page.addView(code)
        page.addView(actionButton("تأیید کد") {
            if (code.text.toString().trim() == "123456") {
                showProfileSetup()
            } else {
                Toast.makeText(this, "کد آزمایشی صحیح نیست. 123456 را وارد کنید.", Toast.LENGTH_LONG).show()
            }
        })
        page.addView(secondaryAuthButton("ویرایش شماره") { showPhoneLogin() })
        page.addView(warning("این کد فقط برای تست مسیر ورود است و پیامک واقعی ارسال نشده است."))
        root.addView(ScrollView(this).apply { addView(page) }, LinearLayout.LayoutParams(-1, -1))
    }

    private fun showProfileSetup() {
        root.removeAllViews()
        val page = authPage()
        authLogo(page, "تکمیل پروفایل", "اطلاعات اولیه را وارد کنید تا محیط برنامه آماده شود")
        val name = authField("نام و نام خانوادگی")
        val city = authField("شهر محل فعالیت")
        val level = authField("سطح تجربه: مبتدی، متوسط یا حرفه‌ای")
        page.addView(name)
        page.addView(city)
        page.addView(level)
        page.addView(actionButton("ذخیره و ورود به برنامه") {
            val fullName = name.text.toString().trim()
            if (fullName.isBlank()) {
                Toast.makeText(this, "لطفاً نام خود را وارد کنید.", Toast.LENGTH_SHORT).show()
            } else {
                getSharedPreferences("packageyar_profile", MODE_PRIVATE).edit()
                    .putBoolean("profile_complete", true)
                    .putString("name", fullName)
                    .putString("phone", pendingPhone)
                    .putString("city", city.text.toString().trim())
                    .putString("experience", level.text.toString().trim())
                    .apply()
                showHome()
            }
        })
        page.addView(secondaryAuthButton("ورود آزمایشی بدون تکمیل پروفایل") {
            getSharedPreferences("packageyar_profile", MODE_PRIVATE).edit()
                .putBoolean("profile_complete", true).putString("name", "کاربر مهمان").apply()
            showHome()
        })
        root.addView(ScrollView(this).apply { addView(page) }, LinearLayout.LayoutParams(-1, -1))
    }

    private fun secondaryAuthButton(title: String, click: () -> Unit): View {
        return Button(this).apply {
            text = title
            textSize = 15f
            isAllCaps = false
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(ink)
            background = GradientDrawable().apply {
                setColor(Color.rgb(20, 36, 58))
                cornerRadius = dp(16).toFloat()
                setStroke(dp(1), gold)
            }
            minimumHeight = dp(58)
            setPadding(dp(18), dp(12), dp(18), dp(12))
            setOnClickListener { click() }
            layoutParams = LinearLayout.LayoutParams(-1, dp(58)).apply {
                topMargin = dp(8)
                bottomMargin = dp(12)
            }
        }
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
        val body = column(8)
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
                            val community = item.optString("provenance_type") == "community"
                            val errorColor = Color.rgb(255, 126, 118)
                            resultBox.addView(infoCard("${item.optString("brand")} • ${item.optString("code")}", ""))
                            resultBox.addView(text(item.optString("summary"), 13, errorColor, true))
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
                            if (item.optString("solution").isNotBlank()) {
                                resultBox.addView(text("راه‌حل و اقدام پیشنهادی", 14, ink, true))
                                resultBox.addView(text(item.optString("solution"), 12, errorColor, false))
                            }
                            resultBox.addView(warning(item.optString("safety")))
                            if (item.optString("source").isNotBlank()) resultBox.addView(text("منبع: " + item.optString("source"), 10, muted, false))
                            val verificationLabel = when {
                                item.optString("provenance_type") == "official_manual" || item.optString("status").startsWith("verified") -> "تأییدشده با منبع رسمی"
                                item.optString("provenance_type") == "community" -> "بازبینی‌شده از منابع غیراسمی و تجربه تعمیرکاران؛ تأیید سازنده نیست"
                                else -> "منبع ثانویه؛ تطبیق مدل الزامی است"
                            }
                            resultBox.addView(text("وضعیت منبع: $verificationLabel", 11, muted, false))
                            val conflicts = item.optJSONArray("unofficial_source_conflicts")
                            if (item.optString("provenance_type") == "community" || (conflicts != null && conflicts.length() > 0)) {
                                resultBox.addView(actionButton("منبع غیراسمی و توضیحات تکمیلی") { showSourceNotes(item) })
                            }
                        }
                    }
                    body.addView(resultBox)
                })
                body.addView(actionButton("مشاهده اطلاعات جامپرها") { showJumperReferences() })
            }
            "انتخاب برند و مدل پکیج" -> {
                body.addView(text("برندهای دارای اطلاعات ثبت‌شده", 16, ink, true))
                val entries = loadErrorEntries().filter { it.optString("provenance_type") != "jumper_reference" }
                val brands = loadBrandCatalog()
                if (brands.isEmpty()) {
                    body.addView(warning("فهرست برندها بارگذاری نشد؛ فایل brands_models.fa.json را بررسی کنید."))
                } else {
                    brands.chunked(2).forEach { pair ->
                        val row = LinearLayout(this).apply {
                            orientation = LinearLayout.HORIZONTAL
                            layoutDirection = View.LAYOUT_DIRECTION_RTL
                        }
                        pair.forEachIndexed { index, item ->
                            val brand = item.optString("name")
                            val count = entries.count { it.optString("brand") == brand }
                            val modelCount = item.optJSONArray("models")?.length() ?: 0
                            row.addView(brandTile(brand, modelCount, count) { showBrandModels(brand) },
                                LinearLayout.LayoutParams(0, 142, 1f).apply {
                                    if (index == 1) marginStart = 10
                                })
                        }
                        if (pair.size == 1) row.addView(View(this), LinearLayout.LayoutParams(0, 142, 1f))
                        body.addView(row, LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = 10 })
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
        val all = mutableListOf<org.json.JSONObject>()
        try {
            val json = assets.open("error_codes.fa.json").bufferedReader(Charsets.UTF_8).use { it.readText() }
            val entries = org.json.JSONObject(json).getJSONArray("entries")
            for (i in 0 until entries.length()) all.add(entries.getJSONObject(i))
        } catch (_: Exception) { }
        try {
            val json = assets.open("butan_database.fa.json").bufferedReader(Charsets.UTF_8).use { it.readText() }
            val db = org.json.JSONObject(json)
            val brand = db.optString("brand", "بوتان")
            val safety = db.optString("safety")
            val official = db.optJSONArray("official") ?: org.json.JSONArray()
            for (i in 0 until official.length()) {
                val row = official.getJSONArray(i)
                val item = org.json.JSONObject()
                item.put("brand", brand)
                item.put("compatible_models", org.json.JSONArray().put(row.optString(0)))
                item.put("code", row.optString(1))
                item.put("summary", row.optString(2))
                item.put("solution", row.optString(3))
                item.put("source", row.optString(4))
                item.put("source_url", row.optString(5))
                item.put("unofficial_source_conflicts", row.optJSONArray(6) ?: org.json.JSONArray())
                item.put("safety", safety)
                item.put("status", "verified")
                item.put("provenance_type", "official_manual")
                item.put("source_note", "این شرح با دفترچه رسمی همین خانواده مدل تطبیق داده شده است؛ به مدل‌های دیگر تعمیم داده نشود.")
                all.add(item)
            }
            val community = db.optJSONArray("community") ?: org.json.JSONArray()
            val seenCommunityRecords = mutableSetOf<String>()
            for (i in 0 until community.length()) {
                val row = community.getJSONArray(i)
                val modelName = row.optString(0).trim()
                val code = row.optString(1).trim()
                val summary = row.optString(2).trim()
                val solution = row.optString(3).trim()
                val isJumper = modelName.contains("جامپر", ignoreCase = true)
                // Preserve jumper/configuration records; show them on their own page, not as error codes.
                if (isJumper) {
                    if (modelName.isBlank() && code.isBlank() && summary.isBlank() && solution.isBlank()) continue
                } else if (code.isBlank() || summary.isBlank()) continue
                // Remove exact duplicate rows while preserving genuinely different notes for the same code.
                val dedupeKey = listOf(modelName, code, summary)
                    .joinToString("|") { it.lowercase().replace(Regex("\\s+"), "") }
                if (!seenCommunityRecords.add(dedupeKey)) continue
                val item = org.json.JSONObject()
                item.put("brand", brand)
                item.put("compatible_models", org.json.JSONArray().put(modelName))
                item.put("code", code)
                item.put("summary", summary)
                item.put("solution", solution)
                item.put("unofficial_details", solution)
                item.put("unofficial_source_conflicts", row.optJSONArray(4) ?: org.json.JSONArray())
                item.put("source", "سه فایل مرجع APK و داده‌های تجربی تعمیرکاران؛ منبع غیراسمی")
                item.put("source_note", if (isJumper) "این یادداشت درباره آرایش یا تنظیم جامپر از فایل‌های مرجع و تجربه تعمیرکاران استخراج شده و منبع غیراسمی است؛ تأیید سازنده محسوب نمی‌شود. شماره برد و نسخه دقیق دستگاه را پیش از هر اقدام تطبیق دهید. تغییر جامپر می‌تواند تنظیمات یا عملکرد حفاظتی دستگاه را تغییر دهد؛ بدون نقشه معتبر و صلاحیت فنی هیچ جامپری را جابه‌جا یا اتصال‌کوتاه نکنید." else "این رکورد از سه فایل مرجع عیب‌یابی استخراج و از نظر ساختار و تکرار بازبینی شده است. برای همین مدل و کد، سند رسمی سازنده در مجموعه منابع احراز نشده؛ بنابراین این توضیح تجربه/منبع غیراسمی است و تأیید سازنده محسوب نمی‌شود. در صورت ناقص بودن شرح، آن را به تفاوت نسخه برد یا تجربه ثبت‌شده منبع نسبت دهید و پیش از اقدام، مدل و برد را تطبیق دهید.")
                item.put("safety", if (isJumper) "تغییر یا پل‌زدن جامپرها بدون نقشه رسمی همان برد ممنوع است؛ حفاظت‌های گاز، شعله، دود و دما را هرگز تغییر ندهید." else safety)
                item.put("status", "reviewed_unofficial")
                item.put("provenance_type", if (isJumper) "jumper_reference" else "community")
                all.add(item)
            }
        } catch (_: Exception) { }
        return all
    }

    private fun loadBrandCatalog(): List<org.json.JSONObject> {
        return try {
            val json = assets.open("database/brands_models.fa.json").bufferedReader(Charsets.UTF_8).use { it.readText() }
            val entries = org.json.JSONObject(json).getJSONArray("brands")
            (0 until entries.length()).map { entries.getJSONObject(it) }
        } catch (_: Exception) { emptyList() }
    }

    private fun showJumperReferences() {
        root.removeAllViews()
        root.addView(header("اطلاعات جامپرها", "یادداشت‌های تنظیم و آرایش جامپر بردها", true))
        val body = column(12)
        body.addView(infoCard("توجه مهم", "این بخش برای نگهداری اطلاعات جامپرها جدا از فهرست کدهای خطاست. داده‌ها از منابع غیراسمی و تجربه تعمیرکاران استخراج شده‌اند؛ پیش از هر اقدام، شماره و نسخه دقیق برد را با منبع معتبر تطبیق دهید."))
        val entries = loadErrorEntries().filter { it.optString("provenance_type") == "jumper_reference" }
        if (entries.isEmpty()) {
            body.addView(warning("در حال حاضر یادداشت جامپری در بانک اطلاعات پیدا نشد؛ داده‌ها حذف نشده‌اند و پس از بارگذاری منبع نمایش داده می‌شوند."))
        } else {
            entries.forEach { item ->
                val label = item.optString("code").ifBlank { "تنظیم جامپر" }
                val model = item.optJSONArray("compatible_models")?.optString(0).orEmpty().ifBlank { "برد / مدل نامشخص" }
                body.addView(infoCard("$model • $label", item.optString("summary")))
                if (item.optString("solution").isNotBlank()) body.addView(text(item.optString("solution"), 12, ink, false))
                body.addView(text("منبع: " + item.optString("source"), 10, muted, false))
                body.addView(actionButton("منبع و توضیحات ایمنی") { showSourceNotes(item) })
            }
        }
        body.addView(warning("جامپر را صرفاً بر اساس شباهت ظاهری یا تجربه یک مدل دیگر جابه‌جا نکنید. هیچ حفاظت ایمنی را پل نزنید."))
        body.addView(actionButton("بازگشت به کدهای خطا") { showSection("جستجوی کد خطا") })
        val scroll = ScrollView(this); scroll.addView(body)
        root.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
    }

    private fun showBrandModels(brand: String) {
        root.removeAllViews()
        root.addView(header("مدل‌های " + brand, "انتخاب مدل برای مشاهده کدهای ثبت‌شده", true))
        val body = column(14)
        val entries = loadErrorEntries().filter { it.optString("brand") == brand && it.optString("provenance_type") != "jumper_reference" }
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
        models.chunked(2).forEach { pair ->
            val row = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                layoutDirection = View.LAYOUT_DIRECTION_RTL
            }
            pair.forEachIndexed { index, model ->
                val count = entries.count { item ->
                    val a = item.optJSONArray("compatible_models") ?: item.optJSONArray("models")
                    a != null && (0 until a.length()).any { a.optString(it) == model }
                }
                row.addView(modelTile(model, count) { showModelErrors(brand, model) },
                    LinearLayout.LayoutParams(0, 108, 1f).apply {
                        if (index == 1) marginStart = 10
                    })
            }
            if (pair.size == 1) row.addView(View(this), LinearLayout.LayoutParams(0, 108, 1f))
            body.addView(row, LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = 9 })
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
            if (item.optString("brand") != brand || item.optString("provenance_type") == "jumper_reference") false else {
                val a = item.optJSONArray("compatible_models") ?: item.optJSONArray("models")
                a != null && (0 until a.length()).any { a.optString(it) == model }
            }
        }
        entries.forEach { item ->
            val community = item.optString("provenance_type") == "community"
            val errorColor = Color.rgb(255, 126, 118)
            body.addView(infoCard(item.optString("code"), ""))
            body.addView(text(item.optString("summary"), 13, errorColor, true))
            body.addView(text(item.optString("solution"), 12, errorColor, false))
            body.addView(text("منبع: " + item.optString("source"), 10, muted, false))
            body.addView(warning(item.optString("safety")))
            val conflicts = item.optJSONArray("unofficial_source_conflicts")
            if (community || (conflicts != null && conflicts.length() > 0)) {
                body.addView(actionButton("منبع غیراسمی و توضیحات تکمیلی") { showSourceNotes(item, true) })
            }
        }
        if (entries.isEmpty()) body.addView(infoCard("کدی ثبت نشده", "برای این مدل هنوز کد خطای مستندی در بانک وجود ندارد."))
        body.addView(actionButton("بازگشت به مدل‌ها") { showBrandModels(brand) })
        val scroll = ScrollView(this); scroll.addView(body)
        root.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
    }

    private fun showSourceNotes(item: org.json.JSONObject, returnToModel: Boolean = false) {
        root.removeAllViews()
        root.addView(header("درباره منبع اطلاعات", "${item.optString("brand")} • ${item.optString("code")}", true))
        val body = column(14)
        val official = item.optString("provenance_type") == "official_manual"
        body.addView(infoCard("نوع منبع", if (official) "شرح اصلی با دفترچه فنی سازنده تطبیق داده شده است." else "این رکورد از فایل‌های مرجع عیب‌یابی و تجربه تعمیرکاران استخراج و از نظر ساختار و تکرار بازبینی شده است؛ منبع آن غیراسمی است و تأیید سازنده محسوب نمی‌شود. اگر توضیح ناقص یا متفاوت بود، ممکن است به تفاوت مدل، نسخه برد یا تجربه ثبت‌شده در منبع مربوط باشد."))
        val note = item.optString("source_note")
        if (note.isNotBlank()) body.addView(infoCard("توضیح", note))
        val details = item.optString("unofficial_details")
        if (details.isNotBlank()) body.addView(infoCard("متن استخراج‌شده از منبع غیراسمی", details))
        val conflicts = item.optJSONArray("unofficial_source_conflicts")
        if (conflicts != null && conflicts.length() > 0) {
            val conflictText = (0 until conflicts.length()).joinToString("\n\n") { "• " + conflicts.optString(it) }
            body.addView(warning("اختلاف یا توضیح مکمل در منابع غیراسمی"))
            body.addView(text(conflictText, 12, Color.rgb(255, 126, 118), false))
        }
        body.addView(infoCard("نکته فنی", "اگر شرح ناقص است یا با مدل/نسخه برد دستگاه تطبیق ندارد، آن را مبنای تعویض قطعه یا دستکاری مدار ایمنی قرار ندهید. ابتدا مدل کامل و شماره برد را تطبیق دهید."))
        val modelName = item.optJSONArray("compatible_models")?.optString(0).orEmpty()
        body.addView(actionButton("بازگشت") {
            if (returnToModel && modelName.isNotBlank()) showModelErrors(item.optString("brand"), modelName)
            else showSection("جستجوی کد خطا")
        })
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
        val normalized = normalizeSearchCode(query)
        return loadErrorEntries().filter { item ->
            if (item.optString("provenance_type") == "jumper_reference") return@filter false
            val code = normalizeSearchCode(item.optString("code"))
            val variants = code.split("/", ",", "،", "|").map { normalizeSearchCode(it) }.filter { it.isNotBlank() }
            normalized.isNotBlank() && (variants.any { it == normalized } || code == normalized)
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
            setPadding(18, 10, 18, 12)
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
        box.addView(text(title, 20, Color.WHITE, true).apply { setPadding(0, 8, 0, 0) })
        box.addView(text(subtitle, 10, Color.rgb(190, 204, 222), false).apply { setPadding(0, 3, 0, 0) })
        return box
    }

    /** کارت برند با نشان تصویری تایپوگرافیک؛ لوگوی رسمی فقط پس از دریافت فایل تأییدشده جایگزین می‌شود. */
    private fun brandTile(name: String, modelCount: Int, errorCount: Int, click: () -> Unit): View {
        val initials = when (name) {
            "ایران رادیاتور" -> "IR"
            "بوتان" -> "BUT"
            "آریستون" -> "AR"
            "بوش" -> "BOSCH"
            "لورچ" -> "L"
            "بایکان" -> "B"
            else -> name.take(2)
        }
        val tile = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(9, 12, 9, 10)
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(27, 47, 73), Color.rgb(14, 29, 49))).apply {
                cornerRadius = 18f
                setStroke(1, Color.rgb(153, 116, 55))
            }
            isClickable = true
            isFocusable = true
            elevation = 2f
            setOnClickListener { click() }
        }
        val logo = TextView(this).apply {
            text = initials
            textSize = if (initials.length > 3) 13f else 18f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            gravity = Gravity.CENTER
            setTextColor(Color.rgb(20, 34, 53))
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(255, 222, 151), Color.rgb(210, 160, 72))).apply {
                cornerRadius = 15f
                setStroke(1, Color.rgb(255, 232, 183))
            }
        }
        tile.addView(logo, LinearLayout.LayoutParams(58, 48))
        tile.addView(text(name, 13, Color.WHITE, true).apply {
            gravity = Gravity.CENTER
            setPadding(0, 9, 0, 3)
        })
        tile.addView(text("$modelCount مدل  •  $errorCount خطا", 9, Color.rgb(178, 193, 214), false).apply {
            gravity = Gravity.CENTER
        })
        tile.addView(text("مشاهده مدل‌ها  ‹", 10, Color.rgb(242, 198, 104), true).apply {
            gravity = Gravity.CENTER
            setPadding(0, 6, 0, 0)
        })
        return tile
    }

    private fun modelTile(model: String, errorCount: Int, click: () -> Unit): View {
        val tile = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(8, 10, 8, 9)
            background = GradientDrawable().apply {
                setColor(Color.rgb(19, 37, 61))
                cornerRadius = 15f
                setStroke(1, Color.rgb(91, 104, 124))
            }
            isClickable = true
            isFocusable = true
            setOnClickListener { click() }
        }
        tile.addView(text("▦", 19, Color.rgb(242, 198, 104), true).apply { gravity = Gravity.CENTER })
        tile.addView(text(model, 12, Color.WHITE, true).apply { gravity = Gravity.CENTER; setPadding(0, 5, 0, 3) })
        tile.addView(text(if (errorCount == 0) "اطلاعات خطا ثبت نشده" else "$errorCount کد خطای مستند", 9,
            Color.rgb(177, 191, 210), false).apply { gravity = Gravity.CENTER })
        return tile
    }

    private fun optionCard(title: String, subtitle: String, click: () -> Unit): View {
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(12, 12, 10, 12)
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(27, 46, 72), Color.rgb(15, 29, 49))).apply {
                cornerRadius = 16f
                setStroke(1, Color.rgb(104, 83, 49))
            }
            isClickable = true
            isFocusable = true
            elevation = 2f
            setOnClickListener { click() }
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = 8 }
        }
        val icon = TextView(this).apply {
            text = "›"
            textSize = 23f
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setTextColor(Color.rgb(19, 31, 49))
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(255, 224, 157), Color.rgb(207, 153, 62))).apply {
                cornerRadius = 12f
            }
        }
        box.addView(icon, LinearLayout.LayoutParams(36, 36))
        val labels = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(10, 0, 0, 0)
            addView(text(title, 14, Color.WHITE, true))
            if (subtitle.isNotBlank()) addView(text(subtitle, 10, Color.rgb(180, 195, 216), false).apply {
                setPadding(0, 4, 0, 0)
            })
        }
        box.addView(labels, LinearLayout.LayoutParams(0, -2, 1f))
        box.addView(text("●", 8, gold, true))
        return box
    }

    private fun infoCard(title: String, detail: String): View {
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(14, 12, 14, 12)
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(25, 43, 68), Color.rgb(16, 31, 52))).apply {
                cornerRadius = 14f
                setStroke(1, Color.rgb(76, 91, 112))
            }
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = 8 }
        }
        box.addView(text(title, 13, gold, true))
        if (detail.isNotBlank()) box.addView(text(detail, 12, Color.rgb(216, 225, 238), false).apply {
            setPadding(0, 6, 0, 0)
        })
        return box
    }

    private fun warning(message: String): View {
        return TextView(this).apply {
            text = "⚠  $message"
            textSize = 11f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.rgb(255, 218, 151))
            setPadding(11, 9, 11, 9)
            background = GradientDrawable().apply {
                setColor(Color.rgb(55, 39, 31))
                cornerRadius = 9f
                setStroke(1, Color.rgb(139, 99, 51))
            }
            textDirection = View.TEXT_DIRECTION_RTL
            gravity = Gravity.RIGHT or Gravity.CENTER_VERTICAL
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = 5 }
        }
    }

    private fun actionButton(title: String, click: () -> Unit): View {
        return Button(this).apply {
            text = title
            textSize = 16f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.rgb(19, 31, 49))
            background = GradientDrawable(GradientDrawable.Orientation.LEFT_RIGHT,
                intArrayOf(Color.rgb(255, 222, 157), Color.rgb(211, 157, 63))).apply {
                cornerRadius = dp(17).toFloat()
                setStroke(dp(1), Color.rgb(255, 232, 183))
            }
            isAllCaps = false
            minimumHeight = dp(62)
            setPadding(dp(20), dp(14), dp(20), dp(14))
            elevation = dp(4).toFloat()
            setOnClickListener { click() }
            layoutParams = LinearLayout.LayoutParams(-1, dp(62)).apply {
                topMargin = dp(8)
                bottomMargin = dp(13)
            }
        }
    }

    private fun column(spacing: Int): LinearLayout = LinearLayout(this).apply {
        orientation = LinearLayout.VERTICAL
        layoutDirection = View.LAYOUT_DIRECTION_RTL
        gravity = Gravity.RIGHT
        setPadding(12, spacing, 12, 18)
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