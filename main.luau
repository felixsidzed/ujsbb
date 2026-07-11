--!optimize 2

local fs = (require)("@lune/fs")
local luau = (require)("@lune/luau")
local serde = (require)("@lune/serde")
local process = (require)("@lune/process")

local rootEnv = {}
local timelineEnv = { vector = vector, math = math, print = print }

local data = {}

local skillKey = 1

function rootEnv.Skill(name, cd, func)
	table.insert(data, {
		ADD = false,
		COOLDOWN = cd,
		DATA = { Line = table.create(1), Req = table.create(1), Prop = table.create(1) },
		KEY = skillKey,
		K_NAME = "SKILL",
		NAME = name,
		["TOOL TIP"] = ""
	})
	skillKey += 1

	local env = table.clone(timelineEnv)
	env._root = data[#data]

	if func then assert(setfenv(func, env))() end
end

function rootEnv.Special(name, cd, func)
	table.insert(data, {
		COOLDOWN = cd,
		DATA = { Line = table.create(1), Req = table.create(1), Prop = table.create(1) },
		K_NAME = "SPECIAL",
		NAME = name,
	})

	local env = table.clone(timelineEnv)
	env._root = data[#data]

	if func then assert(setfenv(func, env))() end
end

function rootEnv.Awakening(name, delay, duration, func)
	table.insert(data, {
		DATA = { Line = table.create(1), Req = table.create(1), Prop = table.create(1) },
		DELAY = delay,
		DURATION = duration,
		K_NAME = "AWAKENING",
		NAME = name,
	})

	local env = table.clone(timelineEnv)
	env._root = data[#data]

	if func then assert(setfenv(func, env))() end
end

function rootEnv.Melee(name, func)
	table.insert(data, {
		DATA = { Line = table.create(1), Req = table.create(1), Prop = table.create(1) },
		K_NAME = "MELEE",
		NAME = name,
	})

	local env = table.clone(timelineEnv)
	env._root = data[#data]

	if func then assert(setfenv(func, env))() end
end

function rootEnv.Chase(name, cd, func)
	table.insert(data, {
		COOLDOWN = cd,
		DATA = { Line = table.create(1), Req = table.create(1), Prop = table.create(1) },
		K_NAME = "CHASE",
		NAME = name,
	})

	local env = table.clone(timelineEnv)
	env._root = data[#data]

	if func then assert(setfenv(func, env))() end
end

-- skill builder
do
	local nbranchCtr = 0
	function timelineEnv.NewBranch(func)
		local _root = (getfenv)(2)._root
		
		if not _root.DATA.Branch then
			_root.DATA.Branch = {}
		end
		
		local id = nbranchCtr
		nbranchCtr += 1

		local bdata = { Req = table.create(1), Line = table.create(1) }
		_root.DATA.Branch[tostring(id)] = bdata
		
		local env = table.clone(timelineEnv)
		env._root = { DATA = bdata }
		
		if func then assert(setfenv(func, env))() end
		return tostring(id)
	end

	function timelineEnv.Skill(move, options)
		options = options or {}

		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			SPEED = options.Speed,
			["HOLD FOR"] = options.Hold,
			K_NAME = "SKILL",
			["ENABLE VARIANTS"] = options.Variants,
			START = options.StartTime,
			MOVE = move,
			["CANCEL LAST"] = options.CancelLast,
		})
	end

	function timelineEnv.Wait(time)
		table.insert((getfenv)(2)._root.DATA.Line, { K_NAME = "WAIT", TIME = time })
	end

	function timelineEnv.Special(move, options)
		options = options or {}

		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			SPEED = options.Speed,
			K_NAME = "SPECIAL",
			MOVE = move,
			["ENABLE VARIANTS"] = options.Variants,
			["CANCEL LAST"] = options.CancelLast,
		})
	end

	function timelineEnv.Velocity(force, options)
		options = options or {}

		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			["RELATIVE FROM BRANCH"] = options.RelativeFromBranch,
			TRACK = options.Track,
			TIME = options.Time,
			["TRUE RAGDOLL"] = options.TrueRagdoll,
			FORCE = force and tostring(force),
			RAGDOLL = options.Ragdoll,
			K_NAME = "VELO",
			["LAST HIT"] = options.LastHit,
			FADE = options.Fade,
		})
	end

	function timelineEnv.Tag(tag, value, mode, options)
		options = options or {}
		-- TODO: use an enum for this
		assert(mode == "add/sub" or mode == "set" or mode == "check")

		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			["ADD/REMOVE"] = mode == "add/sub",
			TIME = options.Time,
			TAG = tag,
			VALUE = tostring(value),
			K_NAME = "TAG",
			BRANCH = options.Branch,
			CHECK = mode == "check",
			SET = mode == "set",
		})
	end

	function timelineEnv.State(state, time, options)
		options = options or {}

		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			["DISABLE BURST"] = options.DisableBurst,
			["CANCEL ON END"] = options.CancelOnEnd,
			TIME = time,
			K_NAME = "STATE",
			["LAST HIT"] = options.LastHit,
			-- TODO: use an enum for this
			STATE = state,
			VALUE = options.Value,
			CHECK = options.Check,
		})
	end

	function timelineEnv.Animation(animUse, startTime, endTime, options)
		options = options or {}

		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "ANIM",
			ANIM_USE = animUse,
			["FADE IN"] = options.FadeIn,
			["FADE OUT"] = options.FadeOut,
			PREVIEW = {startTime, endTime},
			["LAST HIT"] = options.LastHit,
			SPEED = options.Speed,
			LOOPED = options.Looped,
		})
	end

	function timelineEnv.Sound(id, volume, options)
		options = options or {}
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "SFX",
			ID = id,
			START = options.Start,
			END = options.End,
			["FADE IN"] = options.FadeIn,
			["FADE OUT"] = options.FadeOut,
			["PROJECTILE TAG"] = options.ProjectileTag,
			VOLUME = volume,
			GLOBAL = options.Global,
			SPEED = options.Speed,
			CANCEL = options.Cancel,
		})
	end

	function timelineEnv.Connect(signal, range, time)
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "CONNECT",
			SIGNAL = signal,
			RANGE = range,
			TIME = time,
		})
	end

	function timelineEnv.Hitbox(options)
		assert(options)
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "HITBOX",
			DAMAGE = options.Damage,
			SIZE = options.Size and tostring(options.Size),
			POSITION = options.Position and tostring(options.Position),
			ROTATION = options.Rotation and tostring(options.Rotation),
			["SINGLE TARGET"] = options.SingleTarget,
			BLOCKABLE = options.Blockable,
			PREVIEW = options.Preview,
			STUN = options.Stun,
			["STUN ANIM"] = options.StunAnim,
			BRANCH = options.Branch,
			["BRANCH FINISHER"] = options.BranchFinisher,
			["BRANCH TARGET"] = options.BranchTarget,
			DEBREE = options.Debree,
			["IGNORE WAKEUP"] = options.IgnoreWakeup,
			["HIT RAGDOLL"] = options.HitRagdoll,
			["HIT USER"] = options.HitUser,
			["CANCEL ENEMY"] = options.CancelEnemy,
			["PROJECTILE TAG"] = options.ProjectileTag,
			["360 BLOCK"] = options.Block360,
			["CLEAR KNOCKBACK"] = options.ClearKnockback,
		})
	end

	function timelineEnv.Branch(param)
		local _root = (getfenv)(2)._root
		if type(param) == "table" then
			table.insert(_root.DATA.Line, { K_NAME = "BRANCH", RANDOM = table.concat(param, ", "), })
		else
			table.insert(_root.DATA.Line, { K_NAME = "BRANCH", BRANCH = param })
		end
	end

	function timelineEnv.Visual(options)
		assert(options)
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "VISUAL",
			TEXTURE = options.Texture,
			TIME = options.Time,
			SIZE = options.Size and tostring(options.Size),
			POSITION = options.Position and tostring(options.Position),
			ROTATION = options.Rotation and tostring(options.Rotation),
			["ALT SIZE"] = options.AltSize and tostring(options.AltSize),
			["ALT POSITION"] = options.AltPosition and tostring(options.AltPosition),
			["ALT ROTATION"] = options.AltRotation and tostring(options.AltRotation),
			COLOR = options.Color,
			["ALT COLOR"] = options.AltColor,
			OPACITY = options.Opacity,
			["ALT OPACITY"] = options.AltOpacity,
			["EASING STYLE"] = options.EasingStyle,
			["EASING DIRECTION"] = options.EasingDirection,
			AMOUNT = options.Amount,
			["BODY PART"] = options.BodyPart,
			["PROJECTILE TAG"] = options.ProjectileTag,
			["VISUAL TAG"] = options.VisualTag,
			EFFECT = options.Effect,
			["RELATIVE FROM BRANCH"] = options.RelativeFromBranch,
			["CAN COLLIDE"] = options.CanCollide,
			["CANCEL ON INTERRUPT"] = options.CancelOnInterrupt,
			["RUN ON SERVER"] = options.RunOnServer,
			["LAST HIT"] = options.LastHit,
		})
	end

	function timelineEnv.Grab(time, bodyPart, bodyPart2, options)
		options = options or {}
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "GRAB",
			TIME = time,
			["BODY PART"] = bodyPart,
			["BODY PART2"] = bodyPart2,
			POSITION = options.Position and tostring(options.Position),
			ROTATION = options.Rotation and tostring(options.Rotation),
			["LAST HIT"] = options.LastHit,
		})
	end

	function timelineEnv.Projectile(options)
		assert(options)
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "PROJECTILE",
			["ATTACK TYPE"] = options.AttackType,
			DAMAGE = options.Damage,
			SPEED = options.Speed,
			TIME = options.Time,
			SIZE = options.Size and tostring(options.Size),
			POSITION = options.Position and tostring(options.Position),
			ROTATION = options.Rotation and tostring(options.Rotation),
			STUN = options.Stun,
			["STUN ANIM"] = options.StunAnim,
			BLOCKABLE = options.Blockable,
			["360 BLOCK"] = options.Block360,
			["CANCEL ENEMY"] = options.CancelEnemy,
			["CANCEL PROJECTILE"] = options.CancelProjectile,
			["CLEAR KNOCKBACK"] = options.ClearKnockback,
			["IGNORE WAKEUP"] = options.IgnoreWakeup,
			["HIT RAGDOLL"] = options.HitRagdoll,
			["HIT USER"] = options.HitUser,
			["CAN KILL"] = options.CanKill,
			["REFLECT COUNT"] = options.ReflectCount,
			DEBREE = options.Debree,
			CACHE = options.Cache,
			["FILTER INTERVAL"] = options.FilterInterval,
			CONTINUE = options.Continue,
			BRANCH = options.Branch,
			["BRANCH TARGET"] = options.BranchTarget,
			["BRANCH COLLIDED"] = options.BranchCollided,
			["PROJECTILE TAG"] = options.ProjectileTag,
			["AIM LAST HIT"] = options.AimLastHit,
		})
	end

	function timelineEnv.Counter(attackTypes, time, options)
		options = options or {}
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "COUNTER",
			TIME = time,
			STUN = options.Stun,
			REFLECT = options.Reflect,
			["CANCEL ENEMY"] = options.CancelEnemy,
			["REMOVE ON HIT"] = options.RemoveOnHit,
			CONTINUE = options.Continue,
			BRANCH = options.Branch,
			["BRANCH TARGET"] = options.BranchTarget,
			["ATTACK TYPE2"] = table.concat(attackTypes, ","),
		})
	end

	function timelineEnv.Teleport(position, options)
		options = options or {}
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "TELEPORT",
			POSITION = tostring(position),
			ROTATION = options.Rotation and tostring(options.Rotation),
			["RELATIVE FROM BRANCH"] = options.RelativeFromBranch,
			["IGNORE WALLS"] = options.IgnoreWalls,
			["LAST HIT"] = options.LastHit,
			["PROJECTILE TAG"] = options.ProjectileTag,
		})
	end
	
	function timelineEnv.AddAwakening(amount)
		table.insert((getfenv)(2)._root.DATA.Line, { K_NAME = "ULTGIB", AMOUNT = amount })
	end

	function timelineEnv.AddHealth(amount, canKill)
		table.insert((getfenv)(2)._root.DATA.Line, { K_NAME = "HPGIB", AMOUNT = amount, ["CAN KILL"] = canKill })
	end

	function timelineEnv.AddEvasive(amount)
		table.insert((getfenv)(2)._root.DATA.Line, { K_NAME = "EVGIB", AMOUNT = amount })
	end

	function timelineEnv.HitCancel(branch, time, options)
		options = options or {}
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "HITCNCL",
			BRANCH = branch,
			TIME = time,
			FLIP = options.Flip,
			ENDLAG = options.Endlag,
		})
	end

	function timelineEnv.SetCooldown(key, cooldown)
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "SETCD",
			KEY = key,
			COOLDOWN = cooldown,
		})
	end

	function timelineEnv.Loop(loopBack, loopAmount, options)
		options = options or {}
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "LOOP",
			["LOOP BACK"] = loopBack,
			["LOOP AMOUNT"] = loopAmount,
			HOLD = options.Hold,
		})
	end

	function timelineEnv.Look(time, options)
		options = options or {}
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "LOOK",
			TIME = time,
			["CAMERA DIRECTION"] = options.CameraDirection,
			["RELATIVE FROM BRANCH"] = options.RelativeFromBranch,
			GROUNDED = options.Grounded,
			["HORIZONTAL ONLY"] = options.HorizontalOnly,
			SMOOTHNESS = options.Smoothness,
			["LAST HIT"] = options.LastHit,
			["PROJECTILE TAG"] = options.ProjectileTag,
		})
	end

	function timelineEnv.SetMelee(combo, options)
		options = options or {}
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Line, {
			K_NAME = "SETMELEE",
			COMBO = combo,
			OFFSET = options.Offset,
			["LAST HIT"] = options.LastHit,
		})
	end

	function timelineEnv.AddCondition(name, options)
		options = options or {}
		local _root = (getfenv)(2)._root
		table.insert(_root.DATA.Req, {
			K_NAME = name,
			FLIP = options.Flip,
			AMOUNT = options.Amount,
			DURABILITY = options.Durability
		})
	end

	function timelineEnv.SetProperty(key, value)
		local _root = (getfenv)(2)._root
		_root.DATA.Prop[key] = value
	end
end

assert(setfenv(luau.load(luau.compile(fs.readFile("input.luau"), {
	optimizationLevel = 2,
	coverageLevel = 0,
	debugLevel = 1
})), rootEnv))()

for _, v in data do
	v.DATA = serde.encode("json", v.DATA)
	v.DATA = v.DATA:gsub("\"Prop\":{}", "\"Prop\":[]"):gsub("\"Req\":{}", "\"Req\":[]")
end

local result = process.exec("py", { "fuckasslune.py", serde.encode("json", data) })
assert(result.ok, result.stderr)
print(result.stdout)
