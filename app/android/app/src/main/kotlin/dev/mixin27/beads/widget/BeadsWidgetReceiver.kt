package dev.mixin27.beads.widget

import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver

/** Registered in AndroidManifest.xml; the app updates it by this class name. */
class BeadsWidgetReceiver : HomeWidgetGlanceWidgetReceiver<BeadsWidget>() {
    override val glanceAppWidget = BeadsWidget()
}
