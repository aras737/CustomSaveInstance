-- modules/Serializer.lua
-- Exports a lightweight JSON snapshot of instances. This is NOT a full .rbxl save.
-- For real place saving with scripts/decompiler, use the saveinstance loader in main.lua.

local HttpService = game:GetService("HttpService")

local Serializer = {}

local function safeToString(v)
	local ok, s = pcall(tostring, v)
	return ok and s or "<?>"
end

local function serializeValue(v)
	local t = typeof(v)
	if t == "string" or t == "boolean" or t == "number" then
		return v
	end
	if t == "Vector3" then
		return { __type = "Vector3", X = v.X, Y = v.Y, Z = v.Z }
	end
	if t == "Vector2" then
		return { __type = "Vector2", X = v.X, Y = v.Y }
	end
	if t == "Color3" then
		return { __type = "Color3", R = v.R, G = v.G, B = v.B }
	end
	if t == "CFrame" then
		local comps = { v:GetComponents() }
		return { __type = "CFrame", Components = comps }
	end
	if t == "UDim2" then
		return { __type = "UDim2", X = { Scale = v.X.Scale, Offset = v.X.Offset }, Y = { Scale = v.Y.Scale, Offset = v.Y.Offset } }
	end
	if t == "UDim" then
		return { __type = "UDim", Scale = v.Scale, Offset = v.Offset }
	end
	if t == "EnumItem" then
		return { __type = "EnumItem", EnumType = tostring(v.EnumType), Name = v.Name }
	end
	if t == "BrickColor" then
		return { __type = "BrickColor", Name = v.Name }
	end
	if t == "Instance" then
		return { __type = "InstanceRef", ClassName = v.ClassName, Name = v.Name, Path = safeToString(v:GetFullName()) }
	end
	return { __type = t, Value = safeToString(v) }
end

local function tryGet(obj, prop)
	local ok, val = pcall(function()
		return obj[prop]
	end)
	if ok then
		return true, val
	end
	return false, nil
end

local COMMON_PROPS = {
	"Name", "ClassName", "Archivable",
}

local BASEPART_PROPS = {
	"Anchored", "CanCollide", "CanQuery", "CanTouch", "CastShadow",
	"Transparency", "Reflectance", "Material", "Size", "CFrame", "Position",
	"Orientation", "Color", "BrickColor",
}

local MESH_PROPS = {
	"MeshId", "TextureID", "TextureId",
}

local IMAGE_PROPS = {
	"Image", "Texture", "TextureId", "MeshId",
}

local SCRIPT_PROPS = {
	"Disabled",
}

function Serializer.SerializeObject(obj)
	local data = {
		ClassName = obj.ClassName,
		Name = obj.Name,
		FullName = safeToString(obj:GetFullName()),
		ParentName = obj.Parent and obj.Parent.Name or nil,
		Properties = {},
	}

	for _, prop in ipairs(COMMON_PROPS) do
		local ok, val = tryGet(obj, prop)
		if ok then
			data.Properties[prop] = serializeValue(val)
		end
	end

	if obj:IsA("BasePart") then
		for _, prop in ipairs(BASEPART_PROPS) do
			local ok, val = tryGet(obj, prop)
			if ok then
				data.Properties[prop] = serializeValue(val)
			end
		end
	end

	if obj:IsA("MeshPart") or obj:IsA("SpecialMesh") or obj:IsA("FileMesh") then
		for _, prop in ipairs(MESH_PROPS) do
			local ok, val = tryGet(obj, prop)
			if ok and val ~= nil and val ~= "" then
				data.Properties[prop] = serializeValue(val)
			end
		end
	end

	if obj:IsA("Decal") or obj:IsA("Texture") then
		for _, prop in ipairs(IMAGE_PROPS) do
			local ok, val = tryGet(obj, prop)
			if ok and val ~= nil and val ~= "" then
				data.Properties[prop] = serializeValue(val)
			end
		end
	end

	if obj:IsA("LuaSourceContainer") then
		for _, prop in ipairs(SCRIPT_PROPS) do
			local ok, val = tryGet(obj, prop)
			if ok then
				data.Properties[prop] = serializeValue(val)
			end
		end
		-- Source is usually not readable on client; don't attempt to dump it here.
		data.Properties.SourceReadable = false
	end

	return data
end

function Serializer.SaveToJSON(objects, opts)
	opts = opts or {}
	local fileName = opts.FileName or "Aras_Kopya.json"
	local onProgress = opts.OnProgress
	local out = {}

	for i, obj in ipairs(objects) do
		local ok, row = pcall(Serializer.SerializeObject, obj)
		if ok and row then
			out[#out + 1] = row
		end
		if i % 1000 == 0 then
			if onProgress then
				onProgress(i, #objects)
			end
			task.wait()
		end
	end

	local json = HttpService:JSONEncode(out)

	if opts.ReturnOnly then
		return json
	end

	if type(writefile) == "function" then
		writefile(fileName, json)
		return true, fileName, #out
	end

	return false, "Executor writefile desteklemiyor", #out
end

return Serializer
