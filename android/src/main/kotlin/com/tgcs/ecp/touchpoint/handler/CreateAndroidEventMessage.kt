package com.tgcs.ecp.handler

import android.os.Bundle
import android.os.Message
import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.tgcs.ecp.MessageType
import com.tgcs.ecp.event.Event

// TODO: Extracted from Peripheral Agent itself.  Will probably end up in a client lib
fun Event.createAndroidEventMessage(): Message {
    val mapper = jacksonObjectMapper()
    val bundle = Bundle()
    val message = Message()

    bundle.putString("header", mapper.writeValueAsString(this.header))
    bundle.putString("event", mapper.writeValueAsString(this))

    message.what = MessageType.COMMAND.ordinal
    message.obj = bundle

    return message
}
