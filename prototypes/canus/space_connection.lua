local nauvis_space_connection = table.deepcopy(data.raw["space-connection"]["nauvis-fulgora"])

nauvis_space_connection.name = "canus-nauvis-canus"

nauvis_space_connection.order = "y[canus]"

nauvis_space_connection.from = "nauvis"
nauvis_space_connection.to = "canus-canus"

data:extend({ nauvis_space_connection })

local fulgora_space_connection = table.deepcopy(data.raw["space-connection"]["nauvis-fulgora"])

fulgora_space_connection.name = "canus-fulgora-canus"

fulgora_space_connection.order = "z[canus]"

fulgora_space_connection.from = "fulgora"
fulgora_space_connection.to = "canus-canus"

data:extend({ fulgora_space_connection })
