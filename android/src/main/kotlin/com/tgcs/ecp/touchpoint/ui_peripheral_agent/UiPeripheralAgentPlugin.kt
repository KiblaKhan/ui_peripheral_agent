package com.tgcs.ecp.touchpoint.ui_peripheral_agent

import android.app.Activity
import android.app.Service
import android.content.ComponentName
import android.content.Intent
import android.content.ServiceConnection
import android.os.*
import android.util.Log
import androidx.annotation.NonNull

import com.google.gson.Gson
import com.tgcs.ecp.MessageType
import com.tgcs.ecp.event.common.*
import com.tgcs.ecp.event.printer.PrinterPrintNormalRequestEvent
import com.tgcs.ecp.event.printer.PrinterStatusResponseEvent
import com.tgcs.ecp.event.scanner.ScannerDataResponseEvent
import com.tgcs.ecp.event.scanner.ScannerStatusResponseEvent

import com.tgcs.ecp.handler.createAndroidEventMessage
import com.tgcs.ecp.handler.PeripheralEventHandler

import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result


/// Manages the communications between the Flutter/Dart client-side and the
/// Peripheral Agent
class UiPeripheralAgentPlugin: 
    FlutterPlugin, 
    MethodCallHandler, 
    EventChannel.StreamHandler, 
    ActivityAware {

  companion object {
    private const val PERIPHERAL_AGENT_PACKAGE = "com.tgcs.ecp.service"
    private const val PERIPHERAL_AGENT_INTENT = "com.tgcs.ecp.service.PeripheralAgentService"
    private const val OUTBOUND_EVENT_CHANNEL = "ui_peripheral_agent/event"

    private val gson = Gson()
  }
  
  // Inbound requests from client
  private lateinit var methodChannel : MethodChannel

  // Outbound responses to client
  private lateinit var eventChannel: EventChannel
  private var responseEventSink: EventChannel.EventSink? = null

  // Messenger for requests to Peripheral Agent
  private lateinit var serviceRequest: Messenger

  // Messenger for responses from Peripheral Agent
  private lateinit var serviceResponse: Messenger

  // Handle to Activity
  private var activity: Activity? = null


  // Handle requests from the client and route to the Peripheral Agent
  override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
    Log.d("UIPA", "onMethodCall " + call.method)

    when (call.method) {
      "openPrinter" -> serviceRequest.send(PeripheralOpenRequestEvent("PRINTER1").createAndroidEventMessage())
      "sendToPrinter" -> serviceRequest.send(PrinterPrintNormalRequestEvent(
          "PRINTER1", (call.argument<String>("text") ?: "--Missing Text--"), 0).createAndroidEventMessage())
      "closePrinter" -> serviceRequest.send(PeripheralCloseRequestEvent("PRINTER1").createAndroidEventMessage())

      "openScanner" -> serviceRequest.send(PeripheralOpenRequestEvent("SCANNER1").createAndroidEventMessage())
      "enableScanner" -> serviceRequest.send(PeripheralEnableRequestEvent("SCANNER1").createAndroidEventMessage())
      "disableScanner" -> serviceRequest.send(PeripheralDisableRequestEvent("SCANNER1").createAndroidEventMessage())
      "closeScanner" -> serviceRequest.send(PeripheralCloseRequestEvent("SCANNER1").createAndroidEventMessage())

      else -> {
        result.error("UIPA", "Unknown Service Request", call.method)
        return
      }
    }
    result.success("Command Accepted")
  }

  override fun onCancel(argument: Any?) {
  }

  // New client subscription, associate EventSink for outbound messages
  override fun onListen(arguments: Any?, eventSink: EventChannel.EventSink?) {
    responseEventSink = eventSink;
  }

  // Response handler for incoming messages from Peripheral Agent
  private inner class ServiceResponseHandler(
  ) : Handler() {
    // TODO: Fix Handler() deprecation

    val handler = PeripheralEventHandler()

    init {
      handler.registerHandler<PrinterStatusResponseEvent> {        
        Log.d("UIPA", "Printer status: " + it.printerStatus.toString())
        var response = UIPeripheralAgentResponse("PRINTER", "STATUS", it.printerStatus.toString());
        val json = gson.toJson(response)
        responseEventSink?.success(json);
      }

      handler.registerHandler<ScannerDataResponseEvent> {
        Log.d("UIPA","Scanned Data - type: " + it.type + " data: " + it.data)
        var response = UIPeripheralAgentResponse("SCANNER", "DATA", it.type + ',' + it.data)
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<ScannerStatusResponseEvent> {
        Log.d("UIPA","Scanner status: " + it.scannerStatus.toString())
        var response = UIPeripheralAgentResponse("SCANNER", "STATUS", it.scannerStatus.toString());
        val json = gson.toJson(response)
        responseEventSink?.success(json);
      }

      handler.registerHandler<PeripheralOpenResponseEvent> {
        Log.d("UIPA", "Peripheral open response received")
        var response = UIPeripheralAgentResponse("PERIPHERAL", "OPEN", "");
        val json = gson.toJson(response)
        responseEventSink?.success(json);
      }
    }
    override fun handleMessage(message: Message) {
      super.handleMessage(message)
      handler.handleBundle(message.obj as Bundle)
    }
  }

  // Initialiise Peripheral Agent Service
  private val serviceConnection = object : ServiceConnection {
    override fun onServiceConnected(componentName: ComponentName, service: IBinder) {
      Log.d("UIPA", "onServiceConnected")
      serviceRequest = Messenger(service)

      val bundle = Bundle()
      bundle.putStringArrayList(
        "requiredPeripherals",
        ArrayList(listOf("SCANNER1", "PRINTER1"))
      )
      bundle.putString("consumerId", "mobile-pos-1")

      val message = Message()
      message.what = MessageType.INIT.ordinal
      message.replyTo = serviceResponse
      message.obj = bundle

      Log.d("UIPA", "Sending INIT to service")
      serviceRequest.send(message)
    }

    // Handle disconnects from Peripheral Agent service
    override fun onServiceDisconnected(componentName: ComponentName) {
      Log.d("UIPA", "onServiceDisconnected")
      // TODO: Handle disconnects
    }
  }

  // Bind to Peripheral Agent
  override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    Log.d("UIPA", "onAttachedToEngine")

    Log.d("UIPA", "Binding to service")

    try {
      // TODO: Move package to a constant
      val intent = Intent(PERIPHERAL_AGENT_INTENT)
      intent.setPackage(PERIPHERAL_AGENT_PACKAGE)

      // TODO: This is temporary - remove once fixed in Peripheral Agent!
      intent.setClassName("com.tgcs.ecp.android", PERIPHERAL_AGENT_INTENT)

      // Bind and create the Peripheral Agent service
      if (true == flutterPluginBinding.applicationContext.bindService(
        intent,
        serviceConnection,
        Service.BIND_AUTO_CREATE
      )) {
        Log.d("UIPA", "Peripheral Agent service starting")
      } else {
        Log.d("UIPA", "Failed to start Peripheral Agent service")
      }
    } catch(exception: SecurityException) {
      Log.e("UIPA", "Unable to bind to Peripheral Agent - insufficient privileges")
    }

    // Requests arriving from the client
    methodChannel = MethodChannel(flutterPluginBinding.binaryMessenger, "ui_peripheral_agent")
    methodChannel.setMethodCallHandler(this)

    // Responses sent back to the client
    eventChannel = EventChannel(flutterPluginBinding.binaryMessenger, OUTBOUND_EVENT_CHANNEL)
    eventChannel.setStreamHandler(this)
    

    // Messenger for handling responses from Peripheral Agent
    serviceResponse = Messenger(ServiceResponseHandler())
  }

  // No longer attached to Flutter client - clear channels
  override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
    Log.d("UIPA", "onDetachedFromEngine")
    methodChannel.setMethodCallHandler(null)
    eventChannel.setStreamHandler(null)
  }

  // TODO: Manage stream lifecycle
  override fun onAttachedToActivity(binding: ActivityPluginBinding) {
    Log.d("UIPA","onAttachedToActivity")
    this.activity = binding.activity
  }

  override fun onDetachedFromActivity() {
    Log.d("UIPA","onDetachedFromActivity")
    this.activity = null
  }

  override fun onReattachedToActivityForConfigChanges(@NonNull flutterPluginBinding: ActivityPluginBinding) {
    Log.d("UIPA","onReattachedToActivityForConfigChanges")
  }

  override fun onDetachedFromActivityForConfigChanges() {
    Log.d("UIPA","onDetachedFromActivityForConfigChanges")
  }
}
