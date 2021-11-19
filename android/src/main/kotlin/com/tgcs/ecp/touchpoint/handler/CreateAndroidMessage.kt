package com.tgcs.ecp.touchpoint.handler

import android.os.Bundle
import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.tgcs.ecp.touchpoint.MessageHeader
import com.tgcs.ecp.message.MessageType

fun com.tgcs.ecp.message.Message.createAndroidMessage(): android.os.Message {

    val mapper = jacksonObjectMapper()
    val bundle = Bundle()
    val message = android.os.Message()

    bundle.putString("header", mapper.writeValueAsString(MessageHeader(this)))
    bundle.putString("body", mapper.writeValueAsString(this))

    message.what = this.messageType.ordinal
    message.obj = bundle

    return message
}