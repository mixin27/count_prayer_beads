package dev.mixin27.beads.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.ColorFilter
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalContext
import androidx.glance.LocalSize
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.state.GlanceStateDefinition
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import dev.mixin27.beads.MainActivity
import dev.mixin27.beads.R
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import es.antonborri.home_widget.actionStartActivity

/**
 * The home-screen widget: the active counter (or running routine step) as a
 * ring with its count; the wider size adds today's total and the streak.
 * A tap opens that counter in the app. Colours are Calm tokens generated
 * into calm_colors.xml, so the widget follows the system light/dark mode.
 */
class BeadsWidget : GlanceAppWidget() {

    override val stateDefinition: GlanceStateDefinition<*>
        get() = HomeWidgetGlanceStateDefinition()

    override val sizeMode = SizeMode.Responsive(setOf(SMALL, MEDIUM))

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val prefs = currentState<HomeWidgetGlanceState>().preferences
            Content(WidgetSnapshot.parse(prefs.getString(WidgetSnapshot.STORAGE_KEY, null)))
        }
    }

    @Composable
    private fun Content(s: WidgetSnapshot?) {
        val context = LocalContext.current
        val wide = LocalSize.current.width >= MEDIUM.width
        val open = actionStartActivity<MainActivity>(
            context,
            Uri.parse(if (s == null) "beads://counter" else "beads://counter?id=${s.counterId}"),
        )
        Box(
            modifier = GlanceModifier
                .fillMaxSize()
                .appWidgetBackground()
                .cornerRadius(android.R.dimen.system_app_widget_background_radius)
                .background(ColorProvider(R.color.calm_surface))
                .padding(12.dp)
                .clickable(open),
            contentAlignment = Alignment.Center,
        ) {
            when {
                s == null -> Text(
                    context.getString(R.string.widget_empty),
                    style = TextStyle(
                        color = ColorProvider(R.color.calm_text_secondary),
                        fontSize = 13.sp,
                    ),
                )
                wide -> Row(verticalAlignment = Alignment.CenterVertically) {
                    Ring(s, 96)
                    Spacer(GlanceModifier.width(16.dp))
                    Details(context, s)
                }
                else -> Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Ring(s, 84)
                    Name(s, centered = true)
                }
            }
        }
    }

    @Composable
    private fun Ring(s: WidgetSnapshot, sizeDp: Int) {
        val context = LocalContext.current
        Box(modifier = GlanceModifier.size(sizeDp.dp), contentAlignment = Alignment.Center) {
            // Track and arc are white masks tinted by theme colours, so the
            // launcher resolves them for light or dark mode.
            Image(
                provider = ImageProvider(ringBitmap(context, 1f, sizeDp)),
                contentDescription = null,
                colorFilter = ColorFilter.tint(ColorProvider(R.color.calm_surface_raised)),
                modifier = GlanceModifier.size(sizeDp.dp),
            )
            if (s.progress > 0f) {
                Image(
                    provider = ImageProvider(ringBitmap(context, s.progress, sizeDp)),
                    contentDescription = null,
                    colorFilter = ColorFilter.tint(ColorProvider(R.color.calm_accent)),
                    modifier = GlanceModifier.size(sizeDp.dp),
                )
            }
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Text(
                    s.count.toString(),
                    style = TextStyle(
                        color = ColorProvider(R.color.calm_text_primary),
                        fontSize = (sizeDp * 0.3).sp,
                        fontWeight = FontWeight.Normal,
                    ),
                )
                if (s.target > 0) {
                    Text(
                        context.getString(R.string.widget_of_target, s.target),
                        style = TextStyle(
                            color = ColorProvider(R.color.calm_text_muted),
                            fontSize = 11.sp,
                        ),
                    )
                }
            }
        }
    }

    @Composable
    private fun Name(s: WidgetSnapshot, centered: Boolean) {
        Text(
            s.name,
            maxLines = 1,
            style = TextStyle(
                color = ColorProvider(R.color.calm_text_secondary),
                fontSize = 13.sp,
                fontWeight = FontWeight.Medium,
                textAlign = if (centered) androidx.glance.text.TextAlign.Center else null,
            ),
        )
    }

    @Composable
    private fun Details(context: Context, s: WidgetSnapshot) {
        val muted = TextStyle(color = ColorProvider(R.color.calm_text_muted), fontSize = 12.sp)
        val value = TextStyle(color = ColorProvider(R.color.calm_text_primary), fontSize = 14.sp)
        Column {
            Name(s, centered = false)
            if (s.routineStep != null && s.routineOf != null) {
                Text(
                    context.getString(R.string.widget_step_of, s.routineStep, s.routineOf),
                    style = muted,
                )
            } else if (s.rounds > 0) {
                Text(
                    context.resources.getQuantityString(R.plurals.widget_rounds, s.rounds, s.rounds),
                    style = muted,
                )
            }
            Spacer(GlanceModifier.size(8.dp))
            Text(context.getString(R.string.widget_today, s.today), style = value)
            if (s.streak > 0) {
                Text(
                    context.resources.getQuantityString(R.plurals.widget_streak, s.streak, s.streak),
                    style = muted,
                )
            }
        }
    }

    companion object {
        val SMALL = DpSize(110.dp, 110.dp)
        val MEDIUM = DpSize(250.dp, 110.dp)

        /**
         * A white arc from the top, [progress] of a full turn, to be tinted.
         * Glance has no determinate progress ring.
         */
        fun ringBitmap(context: Context, progress: Float, sizeDp: Int): Bitmap {
            val density = context.resources.displayMetrics.density
            val px = (sizeDp * density).toInt().coerceAtLeast(1)
            val stroke = 6f * density
            val bitmap = Bitmap.createBitmap(px, px, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bitmap)
            val inset = stroke / 2
            val oval = RectF(inset, inset, px - inset, px - inset)
            val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = stroke
                strokeCap = Paint.Cap.ROUND
                color = android.graphics.Color.WHITE
            }
            canvas.drawArc(oval, -90f, 360f * progress, false, paint)
            return bitmap
        }
    }
}
