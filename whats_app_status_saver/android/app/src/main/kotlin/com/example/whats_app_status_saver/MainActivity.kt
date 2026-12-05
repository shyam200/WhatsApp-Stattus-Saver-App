package com.example.whats_app_status_saver

import android.annotation.SuppressLint
import android.app.Activity
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.DocumentsContract
import android.util.Log
import com.example.whats_app_status_saver.utils.*
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.*
import java.io.File


class MainActivity : FlutterActivity() {
    private val channelName = PLATFORM_CHANNEL_NAME
    private var methodChannel: MethodChannel? = null
    private var resultCallback: MethodChannel.Result? = null
    private var methodCall: MethodCall? = null
    private var util: WsUtils? = null
    private lateinit var sharedPreferences: SharedPreferences
    private lateinit var prefEditor: SharedPreferences.Editor
    private var directoryUri: Uri? = null


    private fun initData(flutterEngine: FlutterEngine) {
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        util = WsUtils(this)
        sharedPreferences = getSharedPreferences(SHARED_PREF_NAME, MODE_PRIVATE)
        prefEditor = sharedPreferences.edit()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        initData(flutterEngine)
        methodHandlerCalls()
    }


    //Method handler to manage platform calls
    private fun methodHandlerCalls() {
        //Receive data from flutter
        methodChannel?.setMethodCallHandler { call, result ->
            // These calls can run concurrently, so they use their own call/result
            // instead of the shared fields below (those hold the pending result
            // of the directory-permission flow until onActivityResult).
            when (call.method) {
                GENERATE_VIDEO_THUMBNAIL -> {
                    generateVideoThumbnail(call, result)
                    return@setMethodCallHandler
                }
                GET_VIDEO_DURATIONS -> {
                    getVideoDurations(call, result)
                    return@setMethodCallHandler
                }
                OPEN_WHATSAPP -> {
                    result.success(openWhatsApp())
                    return@setMethodCallHandler
                }
            }
            methodCall = call
            resultCallback = result
            when (call.method) {
                CHECK_IF_PERMISSION_ALLOWED -> {
                    isPermissionAllowed()
                }

                GET_DIR_PERMISSION -> {
                    openDirectory()
                }

                GET_FILES -> {
                    buildDocumentContract(directoryUri!!, FILE_TYPE, call.method)
                }

                GET_CACHE_FILES -> {
                    getCacheFiles()
                }
            }

        }
    }

    //Generate a WebP thumbnail for a local video file on a background thread
    private fun generateVideoThumbnail(call: MethodCall, result: MethodChannel.Result) {
        val videoPath = call.argument<String>("video")
        val outputPath = call.argument<String>("output")
        if (videoPath.isNullOrEmpty() || outputPath.isNullOrEmpty()) {
            result.error("INVALID_ARGUMENTS", "'video' and 'output' paths are required", null)
            return
        }
        val maxSize = call.argument<Int>("maxSize") ?: 0
        val quality = call.argument<Int>("quality") ?: 75

        CoroutineScope(Dispatchers.IO).launch {
            try {
                val path = VideoThumbnailGenerator.generate(videoPath, outputPath, maxSize, quality)
                withContext(Dispatchers.Main) { result.success(path) }
            } catch (e: Exception) {
                Log.e("VideoThumbnail", "Thumbnail generation failed for $videoPath", e)
                withContext(Dispatchers.Main) {
                    result.error("THUMBNAIL_FAILED", e.message, null)
                }
            }
        }
    }

    //Read durations (ms, -1 if unknown) for a batch of local videos
    private fun getVideoDurations(call: MethodCall, result: MethodChannel.Result) {
        val paths = call.argument<List<String>>("paths") ?: emptyList()
        CoroutineScope(Dispatchers.IO).launch {
            val durations = paths.map { VideoThumbnailGenerator.durationMs(it) }
            withContext(Dispatchers.Main) { result.success(durations) }
        }
    }

    //Open WhatsApp (or WhatsApp Business); returns false if neither is installed
    private fun openWhatsApp(): Boolean {
        for (pkg in listOf("com.whatsapp", "com.whatsapp.w4b")) {
            val intent = packageManager.getLaunchIntentForPackage(pkg) ?: continue
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            return try {
                startActivity(intent)
                true
            } catch (e: Exception) {
                Log.e("OpenWhatsApp", "Unable to open $pkg", e)
                false
            }
        }
        return false
    }

    //Method to check if permission of the directory is already allowed
    private fun isPermissionAllowed() {
        val uri = sharedPreferences.getString(PERMISSION_URI_KEY, "")
        if (uri != null && uri != "") {
            resultCallback?.success(true)
        } else {
            resultCallback?.success(false)
        }
    }

    private fun getCacheFiles() {
        val uri = sharedPreferences.getString(PERMISSION_URI_KEY, "")

        if (!uri.isNullOrEmpty()) {
            directoryUri = Uri.parse(uri)
            buildAndGetCacheFiles(
                directoryUri!!,
                FILE_TYPE,
                wsCacheDirectory,
                resultCallback,
                this,
                util
            )
        }
    }

    private fun openDirectory() {
        val androidDirPath = Environment.getExternalStorageDirectory().absolutePath
        var isBusinessWp = false;
        var dirPath = androidDirPath + WS_DIRECTORY_PATH

        //check if the normal whats-app does not exists
        if (!File(dirPath).exists()) {
            //check for whats-app business
            val businessWpPath = androidDirPath + WS_BUSINESS_DIRECTORY_PATH
            if (File(businessWpPath).exists()) {
                dirPath = businessWpPath
                isBusinessWp = true;
///                Log.d("wb exists", "URL EXISTS:- $dirPath")
            }
        }
        var docPathUri: String?;
        if (isBusinessWp) {
            docPathUri = util?.convertPathToUriString(WS_BUSINESS_DIRECTORY_PATH, false)
        } else {
            docPathUri =
                util?.convertPathToUriString(WS_DIRECTORY_PATH, false)
        }


        val docUri = Uri.parse(docPathUri)
        // Uri.parse("content://com.android.externalstorage.documents/tree/primary%3AAndroid%2Fmedia%2Fcom.whatsapp%2FWhatsApp%2FMedia%2F.Statuses")

        //To check if the given folder path exists or not


        if (File(dirPath).exists()) {
//            Log.d("URL FOUND", "URL EXISTS:- $dirPath")
        } else {
//            Log.d("URL NOT FOUND", "URL DOESN'T EXISTS:- $dirPath")
            resultCallback?.success(false)
            return
        }
        // Defining the Intent Action that will be triggered from the Page to open the tree to show the folder to the user to seek the permission for
        // that directory
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            if (Build.VERSION.SDK_INT >= API_26) {
                putExtra(DocumentsContract.EXTRA_INITIAL_URI, docUri)
            }
        }


//        docResultLauncherForResult.launch(intent)
        startActivityForResult(intent, ActivityRequestCode)
    }


    ///Method to wait for Activity result and perform actions on the activity result
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        try {
            if (requestCode == ActivityRequestCode
                && resultCode == Activity.RESULT_OK
            ) {
                // The result data contains a URI for the document or directory that
                // the user has selected.
                data?.data?.also { uri ->

                    val takeFlags: Int = Intent.FLAG_GRANT_READ_URI_PERMISSION

                    // Taking persisted permission for the selected directory path to avoid asking permission
                    // Once taken, the permission grant will be remembered across device reboots.
                    contentResolver.takePersistableUriPermission(uri, takeFlags)
                    directoryUri = uri

                    //saving the uri
                    prefEditor.putString(PERMISSION_URI_KEY, uri.toString())
                    prefEditor.commit()
                    resultCallback?.success(true)
                }
            }
        } catch (ex: Exception) {
//            Log.d("OnActivity failure", "ON_ACTIVITY_RESULT FAILED WITH EXCEPTION\n$ex")
            resultCallback?.success(false)
        }
    }

    ///Method to build cache directory and return files from there
    private fun buildAndGetCacheFiles(
        uri: Uri,
        fileType: String,
        cacheDirectoryName: String,
        result: MethodChannel.Result?,
        context: Context,
        util: WsUtils?
    ) {
        if (Build.VERSION.SDK_INT >= API_21) {

            CoroutineScope(Dispatchers.IO).launch {
                cacheToExternalFilesDir(
                    uri,
                    fileType,
                    cacheDirectoryName,
                    result!!,
                    context,
                    util!!
                )
            }
//            Thread(
//                CacheToExternalFilesDir(
//                    uri,
//                    fileType,
//                    cacheDirectoryName,
//                    result!!,
//                    context,
//                    util!!
//                )
//            ).start()
        }
    }

    ///Method to build documents contract and filter files according to type
    @SuppressLint("LongLogTag")
    fun buildDocumentContract(sourceTreeUri: Uri, fileType: String = FILE_TYPE, method: String) {
        try {

            if (Build.VERSION.SDK_INT >= API_21) {
                val parentUri = DocumentsContract.buildChildDocumentsUriUsingTree(
                    sourceTreeUri,
                    DocumentsContract.getTreeDocumentId(sourceTreeUri)
                )
                val contentResolver: ContentResolver = this.context.contentResolver
                var childrenPaths = listOf<String>()
                val cursor = contentResolver.query(
                    parentUri, arrayOf(
                        DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                        DocumentsContract.Document.COLUMN_MIME_TYPE,
                        DocumentsContract.Document.COLUMN_LAST_MODIFIED
                    ),
                    null, null, null
                )
                try {
                    while (cursor!!.moveToNext()) {
                        val docId = cursor.getString(0)
                        val mime = cursor.getString(1)
                        // val lastModified = cursor.getString(2)
                        if (FILETYPES.contains(mime) || fileType == FILE_TYPE) {
                            val child =
                                DocumentsContract.buildChildDocumentsUriUsingTree(
                                    parentUri,
                                    docId
                                ).toString().replace("/children", "")
                            childrenPaths += util?.getPath(Uri.parse(child))!!
                        }
                    }
                } catch (e: Exception) {
//                    Log.e("CONTENT_RESOLVER_EXCEPTION: ", e.message!!)
                } finally {
                    if (cursor != null) {
                        try {
                            cursor.close()
                        } catch (re: RuntimeException) {
//                            Log.e("RUNTIME_EXCEPTION", re.message!!)
                        }
                    }
                }
                resultCallback?.success(childrenPaths)
            } else {
                resultCallback?.notSupported(method, API_21)
            }
        } catch (e: Exception) {
//            Log.e("BUILD_CHILD_DOCUMENTS_PATH_USING_TREE_EXCEPTION: ", e.message!!)
            resultCallback?.success(null)
        }
    }


    ///This class is used to build cache directory and return the files from given directory
    private fun cacheToExternalFilesDir(
        uriPath: Uri,
        fileType: String,
        cacheDirectoryName: String,
        result: MethodChannel.Result,
        context: Context,
        util: WsUtils
    ) {
        try {
            val cachedFilesPath = mutableListOf<String>()

            val sourceTreeUri: Uri = uriPath
            val sourceChildDocumentsUri =
                buildChildDocumentsUriUsingTree(sourceTreeUri, context.contentResolver, context)
            for (uri in sourceChildDocumentsUri!!) {
                val fileName = util.nameFileFromUri(uri).toString()
                if (fileName.contains(fileType.toString()) || fileType == FILE_TYPE) {
                    val copiedPath: String? =
                        util.syncCopyFileToExternalStorage(uri, cacheDirectoryName, fileName)
                    if (copiedPath != null) cachedFilesPath += copiedPath.toString()
                }
            }
            result.success(cachedFilesPath)
        } catch (e: Exception) {
//            Log.e("CACHING_EXCEPTION", "UNABLE TO BUILD CACHE DIR ${e.message!!}")
            result.success(null)
        }
    }
}
