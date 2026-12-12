local canus_latch_set_virtual_signal = {
    type = "virtual-signal",
    name = "canus-latch-set",

    icon = data.raw["virtual-signal"]["signal-S"].icon,

    hidden = true,
    hidden_in_factoriopedia = true,
}

data:extend({ canus_latch_set_virtual_signal })

local canus_latch_reset_virtual_signal = {
    type = "virtual-signal",
    name = "canus-latch-reset",

    icon = data.raw["virtual-signal"]["signal-R"].icon,

    hidden = true,
    hidden_in_factoriopedia = true,
}

data:extend({ canus_latch_reset_virtual_signal })
