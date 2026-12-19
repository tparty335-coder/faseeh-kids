package com.faseeh.kids

import com.google.android.play.core.assetpacks.AssetPackManagerFactory
import com.google.android.play.core.assetpacks.AssetPackState
import com.google.android.play.core.assetpacks.model.AssetPackStatus
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.faseeh.kids/asset_packs"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                val packName = call.argument<String>("packName") ?: "units_6_to_28"
                val manager = AssetPackManagerFactory.getInstance(applicationContext)

                when (call.method) {
                    "getAssetPackPath" -> {
                        val location = manager.getPackLocation(packName)
                        result.success(location?.assetsPath())
                    }
                    "ensureAssetPack" -> {
                        val existing = manager.getPackLocation(packName)
                        if (existing != null) {
                            result.success("available")
                            return@setMethodCallHandler
                        }
                        manager.getPackStates(listOf(packName))
                            .addOnSuccessListener { states ->
                                val state: AssetPackState? = states.packStates()[packName]
                                when (state?.status()) {
                                    AssetPackStatus.COMPLETED -> result.success("available")
                                    AssetPackStatus.PENDING,
                                    AssetPackStatus.DOWNLOADING,
                                    AssetPackStatus.TRANSFERRING -> result.success("downloading")
                                    AssetPackStatus.NOT_INSTALLED,
                                    AssetPackStatus.FAILED,
                                    AssetPackStatus.CANCELED -> {
                                        manager.fetch(listOf(packName))
                                        result.success("downloading")
                                    }
                                    // Inline/sideloaded APK builds have no Play pack metadata.
                                    else -> result.success("available")
                                }
                            }
                            .addOnFailureListener {
                                // Safe fallback when sideloaded without Google Play session.
                                result.success("available")
                            }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
