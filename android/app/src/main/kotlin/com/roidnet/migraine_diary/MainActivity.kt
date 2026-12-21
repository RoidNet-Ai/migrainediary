package com.roidnet.migraine_diary

import android.graphics.Color
import android.view.Gravity
import android.view.View
import android.widget.Button
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import com.google.android.gms.ads.nativead.MediaView
import com.google.android.gms.ads.nativead.NativeAd
import com.google.android.gms.ads.nativead.NativeAdView
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin
import android.content.Context
import io.flutter.plugins.googlemobileads.NativeAdFactory

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        flutterEngine.plugins.add(GoogleMobileAdsPlugin())
        super.configureFlutterEngine(flutterEngine)
        // The app's own native-ad factory: real MediaView, "Ad" badge.
        GoogleMobileAdsPlugin.registerNativeAdFactory(
            flutterEngine,
            "listTile",
            ListTileNativeAdFactory(this)
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        GoogleMobileAdsPlugin.unregisterNativeAdFactory(flutterEngine, "listTile")
        super.cleanUpFlutterEngine(flutterEngine)
    }
}

/// Native ad layout (factory id "listTile"). The main image/video asset
/// renders in a real MediaView bound to the ad's mediaContent, as Google
/// requires; the layout carries a visible "Ad" badge.
class ListTileNativeAdFactory(private val context: Context) : NativeAdFactory {
    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {
        val adView = NativeAdView(context)
        val pad = (12 * context.resources.displayMetrics.density).toInt()

        val badge = TextView(context).apply {
            text = "Ad"
            setBackgroundColor(Color.rgb(250, 171, 0))
            setTextColor(Color.BLACK)
            textSize = 12f
            gravity = Gravity.CENTER
            setPadding(pad / 2, pad / 4, pad / 2, pad / 4)
        }
        val iconView = ImageView(context).apply {
            scaleType = ImageView.ScaleType.FIT_CENTER
            visibility = if (nativeAd.icon == null) View.GONE else View.VISIBLE
            setImageDrawable(nativeAd.icon?.drawable)
        }
        val headline = TextView(context).apply {
            text = nativeAd.headline
            textSize = 16f
            maxLines = 2
        }
        val advertiser = TextView(context).apply {
            text = nativeAd.advertiser
            textSize = 12f
            visibility = if (nativeAd.advertiser == null) View.GONE else View.VISIBLE
        }
        val mediaView = MediaView(context)
        val body = TextView(context).apply {
            text = nativeAd.body
            textSize = 14f
            maxLines = 2
            visibility = if (nativeAd.body == null) View.GONE else View.VISIBLE
        }
        val cta = Button(context).apply {
            text = nativeAd.callToAction
            isClickable = false
            visibility = if (nativeAd.callToAction == null) View.GONE else View.VISIBLE
        }

        val header = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            addView(badge)
            addView(iconView, LinearLayout.LayoutParams(pad * 4, pad * 4))
            addView(headline, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))
        }
        val stack = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(pad, pad, pad, pad)
            addView(header)
            addView(advertiser)
            addView(mediaView, LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, pad * 14))
            addView(body)
            addView(cta)
        }
        adView.addView(stack)
        adView.headlineView = headline
        adView.bodyView = body
        adView.callToActionView = cta
        adView.iconView = iconView
        adView.advertiserView = advertiser
        adView.mediaView = mediaView
        mediaView.mediaContent = nativeAd.mediaContent
        adView.setNativeAd(nativeAd)
        return adView
    }
}
