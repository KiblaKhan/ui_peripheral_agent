package com.tgcs.ecp.touchpoint

import com.tgcs.ecp.message.Message
import com.tgcs.ecp.message.MessageType

class MessageHeader(val messageType: MessageType, val bodySchema: String) {

    constructor(message: Message) : this(message.messageType, message::class.qualifiedName!!) {
    }
}
