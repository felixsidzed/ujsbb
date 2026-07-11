Skill("tlpur", 0, function()
	local spawnBranches = {}

	for i = 35, 0, -1 do
		local pxn = `px{i}`
		local nextb = spawnBranches[i + 1]

		local collided = branch(function()
			Connect(pxn, math.huge, 3)
			if nextb then Branch(nextb) end
		end)
		spawnBranches[i] = NewBranch(function()
			Projectile({
				AttackType = "Projectile",
				Speed = 400,
				Time = 0.05,
				Continue = true,
				Size = vector.one,
				ProjectileTag = pxn,
				FilterInterval = 0.005,
				Rotation = vector.zero,
				BranchCollided = collided,
				Position = vector.create((i % 6) - 2.5, i // 6, 0),
			})

			if nextb then
				Branch(nextb)
			end
		end)
	end

	Branch(spawnBranches[0])
end)
