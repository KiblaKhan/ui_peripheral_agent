package com.tgcs.ecp.touchpoint.ui_peripheral_agent

import android.app.Service
import android.content.ComponentName
import android.content.Intent
import android.content.ServiceConnection
import android.os.*
import android.util.Log
import androidx.annotation.NonNull

import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.google.gson.Gson
import com.tgcs.ecp.peripheral.agent.api.common.BigDecimal
import com.tgcs.ecp.peripheral.agent.api.message.MessageType
import com.tgcs.ecp.peripheral.agent.api.message.common.*
import com.tgcs.ecp.peripheral.agent.api.message.eft.*
import com.tgcs.ecp.peripheral.agent.api.message.peripheral.*
import com.tgcs.ecp.peripheral.agent.api.message.printer.*
import com.tgcs.ecp.peripheral.agent.api.message.scanner.*
import com.tgcs.ecp.peripheral.agent.api.message.session.*

import com.tgcs.ecp.touchpoint.handler.createAndroidMessage
import com.tgcs.ecp.handler.PeripheralMessageHandler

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
    EventChannel.StreamHandler {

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

  // Handle requests from the client and route to the Peripheral Agent
  override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
    Log.d("UIPA", "onMethodCall " + call.method)

    val directIOCommand = call.argument<String>("directIOCommand")
    val directIOParams = call.argument<Map<String,String>>("directIOParams")

    val peripheral = call.argument<String>("peripheral")
    val peripheralList = call.argument<List<String>>("peripheralList")

    val printText = call.argument<String>("text")

    val sessionId = call.argument<String>("sessionId")

    // EFT Payments
    val payRequestData = call.argument<Map<String, String>>("payRequestData")
    val refundRequestData = call.argument<Map<String, String>>("refundRequestData")
    val voidRequestData = call.argument<Map<String, String>>("voidRequestData")

    var _cardEntryMethod = CardEntryMethod.MOBILE
    if (voidRequestData != null) {
      if (voidRequestData?.get("cardEntryMethod")!! == "SWIPE") {
        _cardEntryMethod = CardEntryMethod.SWIPE
      } else if (voidRequestData?.get("cardEntryMethod")!! == "CHIP") {
        _cardEntryMethod = CardEntryMethod.CHIP
      } else if (voidRequestData?.get("cardEntryMethod")!! == "NFC") {
        _cardEntryMethod = CardEntryMethod.NFC
      } else if (voidRequestData?.get("cardEntryMethod")!! == "MOBILE") {
        _cardEntryMethod = CardEntryMethod.MOBILE
      } 
    }
    
    if (refundRequestData != null) {
      if (refundRequestData?.get("cardEntryMethod")!! == "SWIPE") {
        _cardEntryMethod = CardEntryMethod.SWIPE
      } else if (refundRequestData?.get("cardEntryMethod")!! == "CHIP") {
        _cardEntryMethod = CardEntryMethod.CHIP
      } else if (refundRequestData?.get("cardEntryMethod")!! == "NFC") {
        _cardEntryMethod = CardEntryMethod.NFC
      } else if (refundRequestData?.get("cardEntryMethod")!! == "MOBILE") {
        _cardEntryMethod = CardEntryMethod.MOBILE
      } 
    }

    when (call.method) {
      "openSession" -> serviceRequest.send(SessionOpenRequest(peripheralList!!, sessionId!!).createAndroidMessage())
      "closeSession" -> serviceRequest.send(SessionCloseRequest(sessionId!!).createAndroidMessage())

      "getPeripherals" -> serviceRequest.send(GetPeripheralsRequest().createAndroidMessage())

      "enablePeripheral" -> serviceRequest.send(PeripheralEnableRequest(peripheral!!).createAndroidMessage())
      "disablePeripheral" -> serviceRequest.send(PeripheralDisableRequest(peripheral!!).createAndroidMessage())

      "openPeripheral" -> serviceRequest.send(PeripheralOpenRequest(peripheral!!).createAndroidMessage())
      "closePeripheral" -> serviceRequest.send(PeripheralCloseRequest(peripheral!!).createAndroidMessage())

      "claimPeripheral" -> serviceRequest.send(PeripheralClaimRequest(peripheral!!).createAndroidMessage())
      "releasePeripheral" -> serviceRequest.send(PeripheralReleaseRequest(peripheral!!).createAndroidMessage())
 
      "printNormal" -> serviceRequest.send(PrintNormalRequest(peripheral!!, printText!!).createAndroidMessage())

      "enableSoftScan" -> serviceRequest.send(SoftScanEnableRequest(peripheral!!).createAndroidMessage())
      "disableSoftScan" -> serviceRequest.send(SoftScanDisableRequest(peripheral!!).createAndroidMessage())

      "payRequest" -> serviceRequest.send(PayRequest(
          peripheral!!,
          PayRequestData(
            nodeId = payRequestData?.get("nodeId")!!,
            cashierLocale = payRequestData?.get("cashierLocale")!!,
            customerLocale = payRequestData?.get("customerLocale")!!,
            transactionNumber = payRequestData?.get("transactionNumber")!!,
            merchantReference = payRequestData?.get("merchantReference")!!,
            amount = BigDecimal(payRequestData?.get("amount")!!),
            currencyCode = payRequestData?.get("currencyCode")!!
          )
      ).createAndroidMessage())

      "refundRequest" -> serviceRequest.send(RefundRequest(
        peripheral!!,
        RefundRequestData(          
          nodeId = payRequestData?.get("nodeId")!!,
          cashierLocale = payRequestData?.get("cashierLocale")!!,
          customerLocale = payRequestData?.get("customerLocale")!!,
          transactionNumber = payRequestData?.get("transactionNumber")!!,
          merchantReference = payRequestData?.get("merchantReference")!!,
          amount = BigDecimal(payRequestData?.get("amount")!!),
          currencyCode = payRequestData?.get("currencyCode")!!,
          trainingMode = (payRequestData?.get("trainingMode")!!).toBoolean(),
          cardTypes = (payRequestData?.get("cardTypes")!!).split(",").toList(),
          originalAuthorizationDetails = AuthorizationDetails(
            cardNumber = voidRequestData?.get("cardNumber")!!,
            cardEntryMethod = _cardEntryMethod,
            transactionNumber = voidRequestData?.get("transactionNumber")!!,
            authorizationCode = voidRequestData?.get("authorizationCode")!!,
            amountRequested = BigDecimal(voidRequestData?.get("amountRequested")!!),
            currencyCodeRequested = voidRequestData?.get("currencyCodeRequested")!!,
            amountAuthorized = BigDecimal(voidRequestData?.get("amountAuthorized")!!),
            currencyCodeAuthorized = voidRequestData?.get("currencyCodeAuthorized")!!,
            cardTypeUsed = voidRequestData?.get("cardTypeUsed")!!
          )
        )
      ).createAndroidMessage())

      "voidRequest" -> serviceRequest.send(VoidRequest(
        peripheral!!,
        VoidRequestData(
          AuthorizationDetails(
            cardNumber = voidRequestData?.get("cardNumber")!!,
            cardEntryMethod = _cardEntryMethod,
            transactionNumber = voidRequestData?.get("transactionNumber")!!,
            authorizationCode = voidRequestData?.get("authorizationCode")!!,
            amountRequested = BigDecimal(voidRequestData?.get("amountRequested")!!),
            currencyCodeRequested = voidRequestData?.get("currencyCodeRequested")!!,
            amountAuthorized = BigDecimal(voidRequestData?.get("amountAuthorized")!!),
            currencyCodeAuthorized = voidRequestData?.get("currencyCodeAuthorized")!!,
            cardTypeUsed = voidRequestData?.get("cardTypeUsed")!!
          )
        )
      ).createAndroidMessage())

      "directIO" -> serviceRequest.send(DirectIORequest(
          peripheral!!, 
          directIOCommand!!, 
          directIOParams!!,
      ).createAndroidMessage())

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
    responseEventSink = eventSink
  }

  // Response handler for incoming messages from Peripheral Agent
  private inner class ServiceResponseHandler(
  ) : Handler() {
    // TODO: Fix Handler() deprecation

    val handler = PeripheralMessageHandler()

    init {
      handler.registerHandler<ErrorResponse> {
        Log.d("UIPA", "Error response received")
        var response = UIPeripheralAgentResponse(
          it.peripheralId, 
          "ERROR_RESPONSE", 
          it.result.resultCode.toString(), 
          it.result.message.defaultMessage
        )
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<ErrorEvent> {
        Log.d("UIPA", "Error event received")
        var response = UIPeripheralAgentResponse(
          it.peripheralId, 
          "ERROR_EVENT", 
          it.result.resultCode.toString(), 
          it.result.message.defaultMessage
        )
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }

      handler.registerHandler<GetPeripheralsResponse> { 
        Log.d("UIPA", "Get peripherals response received")
        var response = UIPeripheralAgentResponse("_periphagent_", "QUERY", "DETAIL", "TODO")
        // TODO: Handle proper response
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }

      handler.registerHandler<SessionOpenResponse> {        
        Log.d("UIPA", "Session Open")
        var response = UIPeripheralAgentResponse("_periphagent_", "SESSION", "OPENED", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }

      handler.registerHandler<SessionCloseResponse> {        
        Log.d("UIPA", "Session Closed")
        var response = UIPeripheralAgentResponse("_periphagent_", "SESSION", "CLOSED", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }

      handler.registerHandler<PeripheralOpenResponse> {
        Log.d("UIPA", "Peripheral open response received - (peripheralId: " + it.peripheralId + ")")
        var response = UIPeripheralAgentResponse(it.peripheralId, "PERIPHERAL", "OPENED", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<PeripheralEnableResponse> {
        Log.d("UIPA", "Peripheral enable response received")
        var response = UIPeripheralAgentResponse(it.peripheralId, "PERIPHERAL", "ENABLED", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<PeripheralCloseResponse> {
        Log.d("UIPA", "Peripheral close response received")
        var response = UIPeripheralAgentResponse(it.peripheralId, "PERIPHERAL", "CLOSED", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<PeripheralDisableResponse> {
        Log.d("UIPA", "Peripheral disable response received")
        var response = UIPeripheralAgentResponse(it.peripheralId, "PERIPHERAL", "DISABLED", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }      

      handler.registerHandler<PeripheralClaimResponse> {
        Log.d("UIPA", "Peripheral claim response received") 
        var response = UIPeripheralAgentResponse(it.peripheralId, "PERIPHERAL", "CLAIMED", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<PeripheralReleaseResponse> {
        Log.d("UIPA", "Peripheral release response received") 
        var response = UIPeripheralAgentResponse(it.peripheralId, "PERIPHERAL", "RELEASED", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }

      handler.registerHandler<PrinterStatusUpdateEvent> {        
        Log.d("UIPA", "Printer status: " + it.status.toString())
        var response = UIPeripheralAgentResponse(it.peripheralId, "PRINTER", "STATUS", it.status.toString())
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }      
      handler.registerHandler<PrinterOutputCompleteEvent> {
        Log.d("UIPA", "Printer output complete response received")
        var response = UIPeripheralAgentResponse(it.peripheralId, "PRINTER", "COMPLETE", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }

      handler.registerHandler<ScannerStatusUpdateEvent> {
        Log.d("UIPA","Scanner status: " + it.status.toString())
        var response = UIPeripheralAgentResponse(it.peripheralId, "SCANNER", "STATUS", it.status.toString())
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<ScanDataEvent> {
        Log.d("UIPA","Scanned Data - type: " + it.labelType + " data: " + it.data)
        var response = UIPeripheralAgentResponse(it.peripheralId, "SCANNER", "DATA", it.labelType + ',' + it.data)
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<SoftScanDisableResponse> {
        Log.d("UIPA", "SoftScan disable response received") 
        var response = UIPeripheralAgentResponse(it.peripheralId, "SCANNER", "SOFTDISABLE", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<SoftScanEnableResponse> {
        Log.d("UIPA", "SoftScan enable response received") 
        var response = UIPeripheralAgentResponse(it.peripheralId, "SCANNER", "SOFTENABLE", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }      

      handler.registerHandler<PayResponse> {
        Log.d("UIPA", "EFTPay response received")
        var response = UIPeripheralAgentResponse(it.peripheralId, "EFT", "PAY", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<VoidResponse> {
        Log.d("UIPA", "EFTVoid response received")
        var response = UIPeripheralAgentResponse(it.peripheralId, "EFT", "VOID", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<RefundResponse> {
        Log.d("UIPA", "EFTRefund response received")
        var response = UIPeripheralAgentResponse(it.peripheralId, "EFT", "REFUND", "")
        val json = gson.toJson(response)
        responseEventSink?.success(json)
      }

      handler.registerHandler<PayCompleteEvent> {
        Log.d("UIPA", "EFTPayComplete event received")
        val mapper = jacksonObjectMapper()
        var response = UIPeripheralAgentResponse(it.peripheralId, "EFT", "PAY_COMPLETE", mapper.writeValueAsString(it.data.authorizationDetails))
        var json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<VoidCompleteEvent> {
        Log.d("UIPA", "EFTVoidComplete event received")
        val mapper = jacksonObjectMapper()
        var response = UIPeripheralAgentResponse(it.peripheralId, "EFT", "VOID_COMPLETE", mapper.writeValueAsString(it.data.authorizationDetails))
        var json = gson.toJson(response)
        responseEventSink?.success(json)
      }
      handler.registerHandler<RefundCompleteEvent> {
        Log.d("UIPA", "EFTRefundComplete event received")
        val mapper = jacksonObjectMapper()
        var response = UIPeripheralAgentResponse(it.peripheralId, "EFT", "REFUND_COMPLETE", mapper.writeValueAsString(it.data.authorizationDetails))
        var json = gson.toJson(response)
        responseEventSink?.success(json)
      }

      handler.registerHandler<DirectIOResponse> {
        Log.d("UIPA", "DirectIO response received") 
        val mapper = jacksonObjectMapper()
        var response = UIPeripheralAgentResponse(it.peripheralId, "DIRECTIO", "DATA", mapper.writeValueAsString(it.result))
        val json = gson.toJson(response)
        responseEventSink?.success(json)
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

      val message = Message()
      message.what = -1
      message.replyTo = serviceResponse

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
      // Messenger for handling responses from Peripheral Agent
      serviceResponse = Messenger(ServiceResponseHandler())

      val intent = Intent(PERIPHERAL_AGENT_INTENT)
      intent.setPackage(PERIPHERAL_AGENT_PACKAGE)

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
  }

  // No longer attached to Flutter client - clear channels
  override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
    Log.d("UIPA", "onDetachedFromEngine")
    methodChannel.setMethodCallHandler(null)
    eventChannel.setStreamHandler(null)
  }
}
