package com.tgcs.ecp.touchpoint

import com.tgcs.ecp.peripheral.agent.api.message.Message
import com.tgcs.ecp.peripheral.agent.api.message.MessageType

class MessageHeader(val messageType: MessageType, val bodySchema: String) {

    constructor(message: Message) : this(message.messageType, message::class.qualifiedName!!) {
    }
}
