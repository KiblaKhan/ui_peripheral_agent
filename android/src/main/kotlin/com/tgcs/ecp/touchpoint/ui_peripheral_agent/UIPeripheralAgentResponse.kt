package com.tgcs.ecp.touchpoint.ui_peripheral_agent

data class UIPeripheralAgentResponse(
    val peripheralId: String,
    val responseType: String,
    val status: String,
    val data: String
)
