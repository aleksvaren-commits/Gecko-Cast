package com.geckotouch.cast

import android.app.Activity
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Branded Gecko Cast waiting-screen prototype.
 * The visual screen does not imply that AirPlay/Miracast services are active:
 * protocol receiver integration is validated separately.
 */
class MainActivity : Activity() {
    private val lime = Color.rgb(96, 216, 18)
    private val white = Color.rgb(247, 250, 245)
    private val muted = Color.rgb(184, 199, 183)
    private val panel = Color.rgb(13, 53, 31)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = Color.rgb(4, 30, 17)
        window.navigationBarColor = Color.rgb(4, 30, 17)
        window.decorView.systemUiVisibility =
            View.SYSTEM_UI_FLAG_FULLSCREEN or View.SYSTEM_UI_FLAG_HIDE_NAVIGATION or
            View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY or View.SYSTEM_UI_FLAG_LAYOUT_STABLE

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(56), dp(28), dp(56), dp(28))
            background = GradientDrawable(
                GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(3, 35, 20), Color.rgb(5, 65, 27), Color.rgb(2, 24, 16))
            )
        }

        root.addView(text("GECKO CAST", 42f, white, true), centered())
        root.addView(text("Беспроводная трансляция экрана", 22f, muted), centered().apply {
            topMargin = dp(8)
        })

        val status = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            background = rounded(Color.rgb(22, 105, 35), 28)
            setPadding(dp(24), dp(12), dp(24), dp(12))
        }
        status.addView(text("●", 20f, lime, true))
        status.addView(text("  ПРИЁМНИК ЗАПУСКАЕТСЯ", 17f, white, true))
        root.addView(status, centered().apply { topMargin = dp(30) })

        val cards = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
        }
        cards.addView(protocolCard("", "AirPlay", "iPhone • iPad • Mac"))
        cards.addView(space(dp(22)))
        cards.addView(protocolCard("▣", "Miracast", "Windows • совместимые Android"))
        root.addView(cards, centered().apply { topMargin = dp(34) })

        root.addView(text("На устройстве-источнике выберите\nGecko Cast в меню трансляции экрана",
            19f, white), centered().apply { topMargin = dp(30) })

        val footer = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
        }
        footer.addView(text("GECKOTOUCH", 15f, lime, true))
        footer.addView(text("   •   Gecko Cast-75SL", 15f, muted))
        root.addView(footer, centered().apply { topMargin = dp(34) })

        root.addView(text("ПРОТОКОЛ ПРИЁМА ПРОХОДИТ ИНТЕГРАЦИЮ", 11f,
            Color.rgb(145, 169, 145)), centered().apply { topMargin = dp(18) })

        setContentView(root)
    }

    private fun protocolCard(symbol: String, title: String, subtitle: String): View {
        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            background = rounded(panel, 22)
            setPadding(dp(34), dp(24), dp(34), dp(24))
        }
        card.addView(text(symbol, 38f, lime, true))
        card.addView(text(title, 24f, white, true).apply {
            setPadding(0, dp(8), 0, dp(4))
        })
        card.addView(text(subtitle, 14f, muted))
        return card
    }

    private fun text(value: String, size: Float, color: Int, bold: Boolean = false) =
        TextView(this).apply {
            text = value
            textSize = size
            setTextColor(color)
            gravity = Gravity.CENTER
            if (bold) typeface = Typeface.create("sans-serif", Typeface.BOLD)
            includeFontPadding = true
        }

    private fun rounded(color: Int, radius: Int) = GradientDrawable().apply {
        setColor(color)
        cornerRadius = dp(radius).toFloat()
        setStroke(dp(1), Color.argb(90, 96, 216, 18))
    }

    private fun centered() = LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT
    ).apply { gravity = Gravity.CENTER }

    private fun space(width: Int) = View(this).apply {
        layoutParams = LinearLayout.LayoutParams(width, 1)
    }

    private fun dp(value: Int) = (value * resources.displayMetrics.density).toInt()
}