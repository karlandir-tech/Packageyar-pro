package com.packageyar.pro

import android.app.Activity
import android.os.Bundle
import android.graphics.Color
import android.graphics.Typeface
import android.view.Gravity
import android.view.View
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast

class MainActivity : Activity() {
    private val navy = Color.rgb(16, 27, 49)
    private val gold = Color.rgb(214, 168, 79)
    private val ink = Color.rgb(31, 42, 59)
    private val pale = Color.rgb(246, 247, 250)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = navy
        window.navigationBarColor = navy

        val page = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setBackgroundColor(pale)
        }
        val header = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(22, 26, 22, 24)
            setBackgroundColor(navy)
            gravity = Gravity.RIGHT
            layoutDirection = View.LAYOUT_DIRECTION_RTL
        }
        header.addView(label("پکیج‌یار هوشمند", 25, Color.WHITE, true))
        header.addView(label("دستیار تخصصی تعمیر و عیب‌یابی پکیج", 14, gold, false).apply {
            setPadding(0, 7, 0, 0)
        })
        page.addView(header)

        val scroll = ScrollView(this)
        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(16, 18, 16, 24)
        }
        content.addView(label("ابزارهای اصلی", 19, ink, true).apply {
            setPadding(2, 0, 0, 12)
        })

        val items = listOf(
            "عیب‌یابی هوشمند" to "با پاسخ به چند سؤال، مسیر بررسی عیب را پیدا کنید",
            "انتخاب برند و مدل پکیج" to "دسترسی به اطلاعات اختصاصی هر دستگاه",
            "جستجوی کد خطا" to "جستجو بر اساس کد نمایش‌داده‌شده روی دستگاه",
            "راهنمای تعمیر قطعات" to "آشنایی با عملکرد و روش بررسی قطعات",
            "نقشه و شماتیک برد" to "مرجع نقشه‌ها و مسیرهای عیب‌یابی برد",
            "آموزش تصویری تعمیرات" to "آموزش مرحله‌به‌مرحله برای تکنسین‌ها",
            "ابزارهای محاسباتی" to "محاسبات و اندازه‌گیری‌های کاربردی",
            "سوابق تعمیرات" to "ثبت و مرور گزارش سرویس‌ها",
            "علاقه‌مندی‌ها" to "دسترسی سریع به مطالب منتخب",
            "پروفایل و اشتراک" to "مدیریت حساب کاربری"
        )
        items.forEach { (title, desc) ->
            val card = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                layoutDirection = View.LAYOUT_DIRECTION_RTL
                gravity = Gravity.RIGHT
                setPadding(18, 16, 18, 16)
                setBackgroundColor(Color.WHITE)
                elevation = 2f
                isClickable = true
                isFocusable = true
                setOnClickListener {
                    Toast.makeText(this@MainActivity, "این بخش در نسخه‌های بعدی تکمیل می‌شود", Toast.LENGTH_SHORT).show()
                }
            }
            card.addView(label(title, 16, navy, true))
            card.addView(label(desc, 12, Color.DKGRAY, false).apply {
                setPadding(0, 6, 0, 0)
            })
            val lp = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { bottomMargin = 10 }
            content.addView(card, lp)
        }
        content.addView(label("نسخه ۱.۰.۰  •  نسخه پایه در حال توسعه", 11, Color.GRAY, false).apply {
            gravity = Gravity.CENTER
            setPadding(0, 12, 0, 4)
        })
        scroll.addView(content)
        page.addView(scroll, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f
        ))
        setContentView(page)
    }

    private fun label(text: String, size: Int, color: Int, bold: Boolean): TextView =
        TextView(this).apply {
            this.text = text
            textSize = size.toFloat()
            setTextColor(color)
            gravity = Gravity.RIGHT
            typeface = if (bold) Typeface.DEFAULT_BOLD else Typeface.DEFAULT
            textDirection = View.TEXT_DIRECTION_RTL
        }
}
