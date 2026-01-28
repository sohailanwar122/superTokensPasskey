package com.example.demo_app

import android.os.Bundle
import android.util.Base64
import android.util.Log
import androidx.credentials.CreatePublicKeyCredentialRequest
import androidx.credentials.CreatePublicKeyCredentialResponse
import androidx.credentials.CredentialManager
import androidx.credentials.GetCredentialRequest
import androidx.credentials.GetPublicKeyCredentialOption
import androidx.credentials.PublicKeyCredential
import androidx.credentials.exceptions.CreateCredentialException
import androidx.credentials.exceptions.GetCredentialException
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import org.json.JSONObject

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.demo_app/passkey"
    private lateinit var credentialManager: CredentialManager

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        credentialManager = CredentialManager.create(this)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "createCredential" -> {
                    val requestJson = call.argument<String>("requestJson")
                    if (requestJson != null) {
                        createCredential(requestJson, result)
                    } else {
                        result.error("INVALID_ARGUMENT", "requestJson is required", null)
                    }
                }
                "getCredential" -> {
                    val requestJson = call.argument<String>("requestJson")
                    if (requestJson != null) {
                        getCredential(requestJson, result)
                    } else {
                        result.error("INVALID_ARGUMENT", "requestJson is required", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun createCredential(requestJson: String, result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.Main).launch {
            try {
                Log.d("PasskeyDebug", "Creating credential with request: $requestJson")
                
                val request = CreatePublicKeyCredentialRequest(requestJson)
                val response = credentialManager.createCredential(
                    request = request,
                    context = this@MainActivity,
                )

                when (response) {
                    is CreatePublicKeyCredentialResponse -> {
                        val registrationResponseJson = response.registrationResponseJson
                        Log.d("PasskeyDebug", "Credential created successfully: $registrationResponseJson")
                        result.success(registrationResponseJson)
                    }
                    else -> {
                        Log.e("PasskeyDebug", "Unexpected response type")
                        result.error("UNKNOWN_ERROR", "Unexpected response type", null)
                    }
                }
            } catch (e: CreateCredentialException) {
                Log.e("PasskeyDebug", "CreateCredential failed: ${e.message}", e)
                result.error("CREATE_CREDENTIAL_ERROR", e.message ?: "Unknown error", e.toString())
            } catch (e: Exception) {
                Log.e("PasskeyDebug", "Unexpected error: ${e.message}", e)
                result.error("UNKNOWN_ERROR", e.message ?: "Unknown error", e.toString())
            }
        }
    }

    private fun getCredential(requestJson: String, result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.Main).launch {
            try {
                Log.d("PasskeyDebug", "Getting credential with request: $requestJson")
                
                val getPublicKeyCredentialOption = GetPublicKeyCredentialOption(requestJson)
                val getCredRequest = GetCredentialRequest(
                    listOf(getPublicKeyCredentialOption)
                )

                val response = credentialManager.getCredential(
                    request = getCredRequest,
                    context = this@MainActivity,
                )

                when (val credential = response.credential) {
                    is PublicKeyCredential -> {
                        val authenticationResponseJson = credential.authenticationResponseJson
                        Log.d("PasskeyDebug", "Credential retrieved successfully: $authenticationResponseJson")
                        result.success(authenticationResponseJson)
                    }
                    else -> {
                        Log.e("PasskeyDebug", "Unexpected credential type")
                        result.error("UNKNOWN_ERROR", "Unexpected credential type", null)
                    }
                }
            } catch (e: GetCredentialException) {
                Log.e("PasskeyDebug", "GetCredential failed: ${e.message}", e)
                result.error("GET_CREDENTIAL_ERROR", e.message ?: "Unknown error", e.toString())
            } catch (e: Exception) {
                Log.e("PasskeyDebug", "Unexpected error: ${e.message}", e)
                result.error("UNKNOWN_ERROR", e.message ?: "Unknown error", e.toString())
            }
        }
    }
}
