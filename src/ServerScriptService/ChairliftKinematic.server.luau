local RunService = game:GetService("RunService")

local lift = workspace:WaitForChild("ChristlumIdrive")
local SPEED = 50 / 7.5
local EXPECTED_RAILS = 105
local EXPECTED_CHAIRS = 24

lift:SetAttribute("KinematicReady", false)

local rails = {}
for _, instance in lift:GetDescendants() do
	if instance:IsA("BasePart") and instance.Name == "Main Conveyor" then
		table.insert(rails, instance)
	end
end
assert(#rails == EXPECTED_RAILS, `Expected {EXPECTED_RAILS} rails, found {#rails}`)

local endpoints = table.create(#rails * 2)
for railIndex, rail in rails do
	local half = rail.Size.Z * 0.5
	table.insert(endpoints, {
		position = rail.Position - rail.CFrame.LookVector * half,
		railIndex = railIndex,
	})
	table.insert(endpoints, {
		position = rail.Position + rail.CFrame.LookVector * half,
		railIndex = railIndex,
	})
end

local candidates = {}
for first = 1, #endpoints - 1 do
	for second = first + 1, #endpoints do
		if endpoints[first].railIndex ~= endpoints[second].railIndex then
			table.insert(candidates, {
				first = first,
				second = second,
				distance = (endpoints[first].position - endpoints[second].position).Magnitude,
			})
		end
	end
end
table.sort(candidates, function(a, b)
	return a.distance < b.distance
end)

local claimed = {}
local nodes = {}
local nodeByEndpoint = {}
local maxSeam = 0
for _, candidate in candidates do
	if not claimed[candidate.first] and not claimed[candidate.second] then
		claimed[candidate.first] = true
		claimed[candidate.second] = true
		maxSeam = math.max(maxSeam, candidate.distance)

		local nodeIndex = #nodes + 1
		nodes[nodeIndex] = {
			position = (endpoints[candidate.first].position + endpoints[candidate.second].position) * 0.5,
			edges = {},
		}
		nodeByEndpoint[candidate.first] = nodeIndex
		nodeByEndpoint[candidate.second] = nodeIndex
	end
end
assert(#nodes == #rails, `Could not pair every rail endpoint: {#nodes}/{#rails} joints`)

local edges = table.create(#rails)
for railIndex, rail in rails do
	local endpointIndex = (railIndex - 1) * 2 + 1
	local edge = {
		part = rail,
		a = nodeByEndpoint[endpointIndex],
		b = nodeByEndpoint[endpointIndex + 1],
	}
	assert(edge.a and edge.b and edge.a ~= edge.b, `Invalid rail edge {railIndex}`)
	edges[railIndex] = edge
	table.insert(nodes[edge.a].edges, railIndex)
	table.insert(nodes[edge.b].edges, railIndex)
end
for nodeIndex, node in nodes do
	assert(#node.edges == 2, `Joint {nodeIndex} has degree {#node.edges}, expected 2`)
end

local orderedEdges = {}
local usedEdges = {}
local startNode = edges[1].a
local currentNode = startNode
local previousEdge
for step = 1, #edges do
	local edgeIndex
	if step == 1 then
		edgeIndex = 1
	else
		local incident = nodes[currentNode].edges
		edgeIndex = incident[1] ~= previousEdge and incident[1] or incident[2]
	end
	assert(edgeIndex and not usedEdges[edgeIndex], `Rail loop repeats before step {step}`)

	local edge = edges[edgeIndex]
	local nextNode = edge.a == currentNode and edge.b or edge.a
	assert(nextNode, `Rail {edgeIndex} is not connected to joint {currentNode}`)

	usedEdges[edgeIndex] = true
	table.insert(orderedEdges, {
		edgeIndex = edgeIndex,
		from = currentNode,
		to = nextNode,
	})
	previousEdge = edgeIndex
	currentNode = nextNode
end
assert(currentNode == startNode, "Rail path is not a closed loop")
for edgeIndex = 1, #edges do
	assert(usedEdges[edgeIndex], `Rail {edgeIndex} is outside the main loop`)
end

local points = {}
local function addPoint(point)
	if #points == 0 or (points[#points] - point).Magnitude > 0.0001 then
		table.insert(points, point)
	end
end
for _, ordered in orderedEdges do
	local edge = edges[ordered.edgeIndex]
	addPoint(nodes[ordered.from].position)
	addPoint(edge.part.Position)
	addPoint(nodes[ordered.to].position)
end
assert((points[1] - points[#points]).Magnitude < 0.001, "Generated path did not close")

local segments = {}
local totalLength = 0
for index = 1, #points - 1 do
	local length = (points[index + 1] - points[index]).Magnitude
	if length > 0.0001 then
		table.insert(segments, {
			a = points[index],
			b = points[index + 1],
			start = totalLength,
			length = length,
		})
		totalLength += length
	end
end
assert(totalLength > 0, "Chairlift path has no length")

local function wrapDistance(distance)
	return distance - math.floor(distance / totalLength) * totalLength
end

local function samplePath(distance)
	distance = wrapDistance(distance)
	for _, segment in segments do
		local finish = segment.start + segment.length
		if distance < finish then
			return segment.a:Lerp(segment.b, (distance - segment.start) / segment.length)
		end
	end
	return segments[#segments].b
end

local function pathHeading(distance)
	local delta = samplePath(distance + 0.5) - samplePath(distance - 0.5)
	local flat = Vector3.new(delta.X, 0, delta.Z)
	if flat.Magnitude < 0.0001 then
		delta = samplePath(distance + 2) - samplePath(distance)
		flat = Vector3.new(delta.X, 0, delta.Z)
	end
	assert(flat.Magnitude > 0.0001, `No horizontal path heading at {distance}`)
	return flat.Unit
end

local function pathFrame(distance)
	local position = samplePath(distance)
	local heading = pathHeading(distance)
	return CFrame.lookAt(position, position + heading, Vector3.yAxis)
end

local function closestDistance(point)
	local bestDistance = math.huge
	local bestPathDistance = 0
	for _, segment in segments do
		local delta = segment.b - segment.a
		local alpha = math.clamp((point - segment.a):Dot(delta) / delta:Dot(delta), 0, 1)
		local projected = segment.a + delta * alpha
		local distance = (point - projected).Magnitude
		if distance < bestDistance then
			bestDistance = distance
			bestPathDistance = segment.start + segment.length * alpha
		end
	end
	return bestPathDistance
end

local function findSeat(model)
	for _, instance in model:GetDescendants() do
		if instance:IsA("Seat") or instance:IsA("VehicleSeat") then
			return instance
		end
	end
end

local function gripPosition(model)
	local connector = model:FindFirstChild("Connector", true)
	assert(connector, `Chair {model:GetFullName()} has no Connector`)

	local sum = Vector3.zero
	local count = 0
	for _, instance in connector:GetDescendants() do
		if instance:IsA("BasePart") and instance.Name == "C" then
			sum += instance.Position
			count += 1
		end
	end
	assert(count > 0, `Chair {model:GetFullName()} has no connector C parts`)
	return sum / count
end

local chairs = {}
for _, instance in lift:GetDescendants() do
	if instance:IsA("Model") and instance.Name == "Christlum iDrive [Chair]" then
		local seat = findSeat(instance)
		if seat and instance:FindFirstChild("Connector", true) then
			table.insert(chairs, {
				model = instance,
				seat = seat,
			})
		end
	end
end
assert(#chairs == EXPECTED_CHAIRS, `Expected {EXPECTED_CHAIRS} chairs, found {#chairs}`)

for _, chair in chairs do
	local grip = gripPosition(chair.model)
	chair.initialDistance = closestDistance(grip)
	local heading = pathHeading(chair.initialDistance)
	local reference = CFrame.lookAt(grip, grip + heading, Vector3.yAxis)
	chair.pivotOffset = reference:ToObjectSpace(chair.model:GetPivot())

	for _, instance in chair.model:GetDescendants() do
		if instance:IsA("BodyGyro") and instance.Name == "ChairliftUpright" then
			instance:Destroy()
		elseif instance:IsA("BasePart") then
			instance.AssemblyLinearVelocity = Vector3.zero
			instance.AssemblyAngularVelocity = Vector3.zero
			instance.Anchored = true
		end
	end
	chair.seat.Disabled = false
	chair.seat.CanTouch = true
	chair.model:SetAttribute("KinematicControlled", true)
end

table.sort(chairs, function(a, b)
	return a.initialDistance < b.initialDistance
end)

local spacing = totalLength / #chairs
local baseDistance = chairs[1].initialDistance
for index, chair in chairs do
	chair.phase = wrapDistance(baseDistance + (index - 1) * spacing)
	chair.model:SetAttribute("KinematicPhase", chair.phase)
	chair.model:PivotTo(pathFrame(chair.phase) * chair.pivotOffset)
end

lift:SetAttribute("ChairliftRailCount", #rails)
lift:SetAttribute("ChairliftChairCount", #chairs)
lift:SetAttribute("ChairliftLoopLength", totalLength)
lift:SetAttribute("ChairliftSpacing", spacing)
lift:SetAttribute("ChairliftMaxSeam", maxSeam)
lift:SetAttribute("ChairliftSpeed", SPEED)
lift:SetAttribute("ChairliftTestPosition", chairs[1].seat.Position)
lift:SetAttribute("KinematicReady", true)

local progress = 0
RunService.PreSimulation:Connect(function(deltaTime)
	progress = wrapDistance(progress + SPEED * math.min(deltaTime, 0.1))
	for _, chair in chairs do
		local distance = wrapDistance(chair.phase + progress)
		chair.model:PivotTo(pathFrame(distance) * chair.pivotOffset)
		chair.model:SetAttribute("KinematicDistance", distance)
	end
end)

print(string.format(
	"[ChairliftKinematic] ready: %d rails, %d chairs, loop %.2f, spacing %.2f, max seam %.3f",
	#rails,
	#chairs,
	totalLength,
	spacing,
	maxSeam
))
