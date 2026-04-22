package com.zendetox.dopamine_reset

import android.content.Context
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.view.View
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.content.ContextCompat

class BlockingOverlayView(
    context: Context,
    private val blockedPackage: String,
    private val onGoBack: () -> Unit
) : FrameLayout(context) {

    init {
        setupUI()
    }

    private fun setupUI() {
        // Full-screen dark background with gradient
        val background = GradientDrawable(
            GradientDrawable.Orientation.TOP_BOTTOM,
            intArrayOf(
                Color.parseColor("#08080F"),
                Color.parseColor("#0E0E1A")
            )
        )
        this.background = background

        val container = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(64, 0, 64, 0)
        }

        // Shield emoji
        val shieldEmoji = TextView(context).apply {
            text = "🛡️"
            textSize = 72f
            gravity = Gravity.CENTER
        }

        // Title
        val titleText = TextView(context).apply {
            text = "Stay Focused"
            textSize = 32f
            setTextColor(Color.parseColor("#F0F0FF"))
            gravity = Gravity.CENTER
            setPadding(0, 32, 0, 0)
            typeface = android.graphics.Typeface.DEFAULT_BOLD
        }

        // Subtitle
        val subtitleText = TextView(context).apply {
            text = "This app is blocked to protect your\ndopamine score."
            textSize = 16f
            setTextColor(Color.parseColor("#B0B0CC"))
            gravity = Gravity.CENTER
            setLineSpacing(0f, 1.5f)
            setPadding(0, 16, 0, 0)
        }

        // Score reminder
        val scoreText = TextView(context).apply {
            text = "Come back later 💪"
            textSize = 14f
            setTextColor(Color.parseColor("#6B6B8A"))
            gravity = Gravity.CENTER
            setPadding(0, 8, 0, 0)
        }

        // Spacer
        val spacer = View(context).apply {
            layoutParams = LinearLayout.LayoutParams(1, 80)
        }

        // Go Back button
        val goBackButton = TextView(context).apply {
            text = "← Go Back"
            textSize = 16f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(48, 32, 48, 32)
            setBackground(GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = 48f
                colors = intArrayOf(
                    Color.parseColor("#7C3AED"),
                    Color.parseColor("#06B6D4")
                )
                gradientType = GradientDrawable.LINEAR_GRADIENT
                orientation = GradientDrawable.Orientation.LEFT_RIGHT
            })
            setOnClickListener { onGoBack() }
        }

        container.addView(shieldEmoji)
        container.addView(titleText)
        container.addView(subtitleText)
        container.addView(scoreText)
        container.addView(spacer)
        container.addView(goBackButton)

        this.addView(container, LayoutParams(
            LayoutParams.MATCH_PARENT,
            LayoutParams.MATCH_PARENT
        ))
    }
}
