package com.tgcs.ecp.handler

import android.os.Bundle
import android.util.Log
import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.fasterxml.jackson.module.kotlin.readValue
import com.tgcs.ecp.event.Event
import com.tgcs.ecp.event.FullEventHeader

// TODO: Extracted from Peripheral Agent itself.  Will probably end up in a client lib
class PeripheralEventHandler {
    val mapper = jacksonObjectMapper()
    val converters = mutableMapOf<String, (s: String) -> Event>()
    val handlers = mutableMapOf<String, (e: Event) -> Unit>()

    inline fun <reified E : Event> registerHandler(crossinline handler: (e: E) -> Unit) {
        converters[E::class.simpleName!!] = {
            mapper.readValue(it) as E
        }

        handlers[E::class.simpleName!!] = {
            if (it is E) handler(it)
        }
    }

    fun handleBundle(bundle: Bundle) {
        // TODO: Check if keys exist etc.
        val headerString = bundle.getString("header")!!
        val eventString = bundle.getString("event")!!

        Log.d("UIPA", "handleBundle: headerString = $headerString")

        val header: FullEventHeader = mapper.readValue(headerString)

        val event = converters[header.className]?.invoke(eventString)
        if (event != null) {
            handlers[header.className]?.invoke(event)
        }
    }
}
