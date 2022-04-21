package com.tgcs.ecp.handler

import android.os.Bundle
import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.fasterxml.jackson.module.kotlin.readValue
import com.tgcs.ecp.touchpoint.MessageHeader
import com.tgcs.ecp.peripheral.agent.api.message.Message

class PeripheralMessageHandler {
    val mapper = jacksonObjectMapper()
    val converters = mutableMapOf<String, (s: String) -> Message>()
    val handlers = mutableMapOf<String, (e: Message) -> Unit>()

    inline fun <reified E : Message> registerHandler(crossinline handler: (e: E) -> Unit) {
        converters[E::class.qualifiedName!!] = {
            mapper.readValue(it) as E
        }

        handlers[E::class.qualifiedName!!] = {
            if (it is E) handler(it)
        }
    }

    fun handleBundle(bundle: Bundle) {
        // TODO: Check if keys exist etc.
        val headerString = bundle.getString("header")!!
        val bodyString = bundle.getString("body")!!

        val header: MessageHeader = mapper.readValue(headerString)

        val message = converters[header.bodySchema]?.invoke(bodyString)
        if (message != null) {
            handlers[header.bodySchema]?.invoke(message)
        }
    }
}