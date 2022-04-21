package com.tgcs.ecp.touchpoint.handler

import android.os.Bundle
import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.tgcs.ecp.touchpoint.MessageHeader

fun com.tgcs.ecp.peripheral.agent.api.message.Message.createAndroidMessage(): android.os.Message {

    val mapper = jacksonObjectMapper()
    val bundle = Bundle()
    val message = android.os.Message()

    bundle.putString("header", mapper.writeValueAsString(MessageHeader(this)))
    bundle.putString("body", mapper.writeValueAsString(this))

    message.what = this.messageType.ordinal
    message.obj = bundle

    return message
}