package com.packageyar.pro

import android.app.Activity
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.view.View
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/**
 * صفحه خانه با زبان بصری مرجع Rork:
 * سرمه‌ای عمیق، کارت‌های لایه‌ای، قاب طلایی، آیکون‌های درشت و مسیرهای دسترسی سریع.
 */
object PremiumHome {
    private val bg = Color.rgb(7, 15, 30)
    private val navy = Color.rgb(12, 26, 49)
    private val card = Color.rgb(17, 35, 62)
    private val gold = Color.rgb(242, 195, 91)
    private val paleGold = Color.rgb(255, 222, 151)
    private val white = Color.rgb(244, 246, 251)
    private val muted = Color.rgb(164, 178, 200)
    private val teal = Color.rgb(47, 183, 166)

    data class Tile(val icon: String, val title: String, val subtitle: String)

    fun build(activity: Activity, onSection: (String) -> Unit): View {
        val page = LinearLayout(activity).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setBackgroundColor(bg)
        }
        val scroll = ScrollView(activity).apply { isFillViewport = true }
        val body = LinearLayout(activity).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(dp(activity, 18), dp(activity, 16), dp(activity, 18), dp(activity, 20))
        }

        val brand = LinearLayout(activity).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(dp(activity, 4), dp(activity, 8), dp(activity, 4), dp(activity, 18))
        }
        val mark = TextView(activity).apply {
            text = "P"
            textSize = 25f
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setTextColor(navy)
            background = shape(gold, 15, gold, 1)
        }
        brand.addView(mark, LinearLayout.LayoutParams(dp(activity, 52), dp(activity, 52)))
        val brandText = LinearLayout(activity).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(activity, 12), 0, 0, 0)
            addView(label(activity, "PackageYar PRO", 19, white, true))
            addView(label(activity, "پکیج‌یار هوشمند، همراه تعمیرکاران", 11, paleGold, false))
        }
        brand.addView(brandText, LinearLayout.LayoutParams(0, -2, 1f))
        val status = TextView(activity).apply {
            text = "PRO"
            textSize = 10f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(gold)
            gravity = Gravity.CENTER
            setPadding(dp(activity, 10), dp(activity, 6), dp(activity, 10), dp(activity, 6))
            background = shape(navy, 30, gold, 1)
        }
        brand.addView(status)
        body.addView(brand)

        val hero = LinearLayout(activity).apply {
            orientation = LinearLayout.VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(dp(activity, 20), dp(activity, 20), dp(activity, 20), dp(activity, 20))
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(31, 57, 91), Color.rgb(12, 28, 52))).apply {
                cornerRadius = dp(activity, 22).toFloat()
                setStroke(dp(activity, 1), gold)
            }
        }
        hero.addView(label(activity, "دستیار تخصصی تعمیرکاران پکیج", 18, white, true))
        hero.addView(label(activity, "عیب‌یابی دقیق‌تر، دسترسی سریع‌تر به اطلاعات فنی", 12, paleGold, false).apply {
            setPadding(0, dp(activity, 7), 0, dp(activity, 14))
        })
        val heroActions = LinearLayout(activity).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            gravity = Gravity.CENTER_VERTICAL
        }
        heroActions.addView(chip(activity, "⌕  عیب‌یابی هوشمند", gold, navy) { onSection("عیب‌یابی هوشمند") },
            LinearLayout.LayoutParams(0, dp(activity, 43), 1f))
        heroActions.addView(chip(activity, "کدهای خطا  ›", card, white) { onSection("جستجوی کد خطا") },
            LinearLayout.LayoutParams(0, dp(activity, 43), 1f).apply { marginStart = dp(activity, 8) })
        hero.addView(heroActions)
        body.addView(hero)

        body.addView(sectionHeading(activity, "دسترسی سریع", "ابزارهای اصلی تعمیر و عیب‌یابی"))
        val quick = listOf(
            Tile("⌕", "عیب‌یابی هوشمند", "تشخیص مرحله‌ای ایراد"),
            Tile("!", "جستجوی کد خطا", "بانک کدهای خطا"),
            Tile("▦", "انتخاب برند و مدل پکیج", "اطلاعات متناسب با دستگاه"),
            Tile("⚙", "راهنمای تعمیر قطعات", "شناخت و بررسی قطعات"),
            Tile("⌗", "نقشه و شماتیک برد", "مدارها و اتصالات"),
            Tile("▶", "آموزش تصویری تعمیرات", "آموزش گام‌به‌گام"),
            Tile("＋", "ابزارهای محاسباتی", "محاسبه‌های کاربردی"),
            Tile("▤", "سوابق تعمیرات", "گزارش کارها")
        )
        quick.chunked(2).forEach { pair ->
            val row = LinearLayout(activity).apply {
                orientation = LinearLayout.HORIZONTAL
                layoutDirection = View.LAYOUT_DIRECTION_RTL
            }
            pair.forEachIndexed { index, tile ->
                row.addView(tile(activity, tile) { onSection(tile.title) },
                    LinearLayout.LayoutParams(0, dp(activity, 116), 1f).apply {
                        if (index == 1) marginStart = dp(activity, 10)
                    })
            }
            body.addView(row, LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = dp(activity, 10) })
        }

        body.addView(sectionHeading(activity, "بخش‌های کاربری", "دسترسی و مدیریت محتوای شخصی"))
        val personal = LinearLayout(activity).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
        }
        listOf(
            Tile("♡", "علاقه‌مندی‌ها", "مطالب ذخیره‌شده"),
            Tile("♙", "پروفایل و اشتراک", "حساب کاربری")
        ).forEachIndexed { index, tile ->
            personal.addView(tile(activity, tile) { onSection(tile.title) },
                LinearLayout.LayoutParams(0, dp(activity, 105), 1f).apply {
                    if (index == 1) marginStart = dp(activity, 10)
                })
        }
        body.addView(personal)
        body.addView(TextView(activity).apply {
            text = "نسخه توسعه • بانک اطلاعات آفلاین"
            textSize = 10f
            gravity = Gravity.CENTER
            setTextColor(muted)
            setPadding(0, dp(activity, 18), 0, dp(activity, 8))
        })

        scroll.addView(body)
        page.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
        val nav = LinearLayout(activity).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            gravity = Gravity.CENTER
            setPadding(dp(activity, 8), dp(activity, 8), dp(activity, 8), dp(activity, 8))
            background = shape(navy, 0, Color.rgb(38, 57, 83), 1)
        }
        listOf("⌂\nخانه", "▣\nپروفایل", "▦\nابزارها", "▶\nآموزش").forEachIndexed { index, item ->
            val parts = item.split("\n")
            val cell = LinearLayout(activity).apply {
                orientation = LinearLayout.VERTICAL
                gravity = Gravity.CENTER
                setPadding(0, dp(activity, 3), 0, dp(activity, 3))
                addView(TextView(activity).apply {
                    text = parts[0]
                    textSize = 19f
                    gravity = Gravity.CENTER
                    setTextColor(if (index == 0) gold else muted)
                })
                addView(TextView(activity).apply {
                    text = parts[1]
                    textSize = 10f
                    gravity = Gravity.CENTER
                    setTextColor(if (index == 0) gold else muted)
                })
                setOnClickListener {
                    when (index) {
                        1 -> onSection("پروفایل و اشتراک")
                        2 -> onSection("ابزارهای محاسباتی")
                        3 -> onSection("آموزش تصویری تعمیرات")
                        else -> { scroll.smoothScrollTo(0, 0) }
                    }
                }
            }
            nav.addView(cell, LinearLayout.LayoutParams(0, -2, 1f))
        }
        page.addView(nav)
        return page
    }

    private fun tile(activity: Activity, item: Tile, click: () -> Unit): View =
        LinearLayout(activity).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            setPadding(dp(activity, 12), dp(activity, 12), dp(activity, 12), dp(activity, 12))
            background = shape(card, 17, Color.rgb(116, 91, 48), 1)
            isClickable = true
            isFocusable = true
            setOnClickListener { click() }
            val icon = TextView(activity).apply {
                text = item.icon
                textSize = 23f
                gravity = Gravity.CENTER
                setTextColor(gold)
                background = shape(navy, 12, gold, 1)
            }
            addView(icon, LinearLayout.LayoutParams(dp(activity, 43), dp(activity, 43)))
            val copy = LinearLayout(activity).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(dp(activity, 10), 0, 0, 0)
                addView(label(activity, item.title, 12, white, true))
                addView(label(activity, item.subtitle, 9, muted, false).apply {
                    setPadding(0, dp(activity, 4), 0, 0)
                })
            }
            addView(copy, LinearLayout.LayoutParams(0, -2, 1f))
        }

    private fun sectionHeading(a: Activity, title: String, subtitle: String) =
        LinearLayout(a).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(a, 2), dp(a, 22), 0, dp(a, 12))
            addView(label(a, title, 16, white, true))
            addView(label(a, subtitle, 10, muted, false).apply { setPadding(0, dp(a, 4), 0, 0) })
        }

    private fun chip(a: Activity, title: String, fill: Int, ink: Int, click: () -> Unit) =
        TextView(a).apply {
            text = title
            textSize = 11f
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setTextColor(ink)
            background = shape(fill, 12, if (fill == gold) gold else Color.rgb(83, 106, 137), 1)
            setOnClickListener { click() }
        }

    private fun label(a: Activity, value: String, size: Int, color: Int, bold: Boolean) =
        TextView(a).apply {
            text = value
            textSize = size.toFloat()
            setTextColor(color)
            gravity = Gravity.RIGHT
            textDirection = View.TEXT_DIRECTION_RTL
            if (bold) typeface = Typeface.DEFAULT_BOLD
        }

    private fun shape(fill: Int, radius: Int, stroke: Int? = null, width: Int = 0) =
        GradientDrawable().apply {
            setColor(fill)
            cornerRadius = radius.toFloat()
            if (stroke != null) setStroke(width, stroke)
        }

    private fun dp(a: Activity, value: Int): Int = (value * a.resources.displayMetrics.density).toInt()
}
