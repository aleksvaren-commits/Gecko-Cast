package com.geckotouch.cast

import android.app.Activity
import android.graphics.Color
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Initial UI shell only. No AirPlay, Miracast or Google Cast receiver
 * is implemented yet; protocol support follows hardware feasibility tests.
 */
class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(48, 48, 48, 48)
            setBackgroundColor(Color.rgb(13, 18, 30))
        }

        root.addView(label("GECKO CAST", 34f, Color.WHITE), matchWrap())
        root.addView(label("Wireless display receiver", 18f, Color.rgb(166, 180, 202)), matchWrap())
        root.addView(
            label("Receiver shell ready\nProtocol modules are not enabled yet.", 16f, Color.rgb(120, 220, 170)),
            LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT).apply {
                topMargin = 48
            }
        )
        setContentView(root)
    }

    private fun label(value: String, size: Float, color: Int) = TextView(this).apply {
        text = value
        textSize = size
        setTextColor(color)
        gravity = Gravity.CENTER
    }

    private fun matchWrap() = LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT
    )
}
