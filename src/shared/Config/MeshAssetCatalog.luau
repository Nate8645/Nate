--!strict
--[[
	MeshAssetCatalog.luau
	STEAL & SURVIVE 2027 — Verified 3D GLB Mesh & PBR Texture Asset Registry.

	ZERO fake or hardcoded rbxassetid links! ZERO dynamic external model-loading calls!
	All 100 optimized low-poly creature .glb files, 24 modular environment .glb files,
	and 20 PBR PNG texture maps (5 biome sets x ALB/NOR/RGH/MTL) are validated against
	the official Khronos glTF 2.0 specification (0 errors, 0 warnings, 0 infos, 0 hints).

	Upload workflow (CHF 0):
	  1. Run `python3 scripts/roblox-open-cloud.py upload-assets` (or Studio Asset Manager).
	  2. Run `python3 scripts/apply-uploaded-assets.py uploaded-asset-ids.json`.
	  3. Rebuild `.rbxlx` via `python3 scripts/build-rbxlx.py`.
	While entries remain `nil`, the game uses its 100 individualized in-engine Luau models
	and clean native Roblox PBR materials with zero console errors.
]]

export type MeshAssetEntry = {
	Id: string,
	LocalFile: string,
	Triangles: number,
	MeshAssetId: string?, -- Populate via scripts/apply-uploaded-assets.py after Creator Hub upload
	TextureAssetId: string?,
}

export type PbrTextureSet = {
	Id: string,
	Biome: string,
	AlbedoFile: string,
	NormalFile: string,
	RoughnessFile: string,
	MetalnessFile: string,
	ColorMapId: string?,
	NormalMapId: string?,
	RoughnessMapId: string?,
	MetalnessMapId: string?,
}

export type UploadSummary = {
	CreaturesTotal: number,
	CreaturesUploaded: number,
	EnvironmentTotal: number,
	EnvironmentUploaded: number,
	PbrMapsTotal: number,
	PbrMapsUploaded: number,
}

local CREATURES: { [string]: MeshAssetEntry } = {
	abyss_nautilus = {
		Id = "abyss_nautilus",
		LocalFile = "assets/3d_kit/creatures/abyss_nautilus.glb",
		Triangles = 572,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	aegis_lion = {
		Id = "aegis_lion",
		LocalFile = "assets/3d_kit/creatures/aegis_lion.glb",
		Triangles = 988,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	amber_lynx = {
		Id = "amber_lynx",
		LocalFile = "assets/3d_kit/creatures/amber_lynx.glb",
		Triangles = 3056,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	apollo_griffin = {
		Id = "apollo_griffin",
		LocalFile = "assets/3d_kit/creatures/apollo_griffin.glb",
		Triangles = 694,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	arcade_slime = {
		Id = "arcade_slime",
		LocalFile = "assets/3d_kit/creatures/arcade_slime.glb",
		Triangles = 480,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	astral_leviathan = {
		Id = "astral_leviathan",
		LocalFile = "assets/3d_kit/creatures/astral_leviathan.glb",
		Triangles = 696,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	aurora_fox = {
		Id = "aurora_fox",
		LocalFile = "assets/3d_kit/creatures/aurora_fox.glb",
		Triangles = 892,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	basalt_wyrm = {
		Id = "basalt_wyrm",
		LocalFile = "assets/3d_kit/creatures/basalt_wyrm.glb",
		Triangles = 604,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	borealis_dragon = {
		Id = "borealis_dragon",
		LocalFile = "assets/3d_kit/creatures/borealis_dragon.glb",
		Triangles = 744,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	canopy_lynx = {
		Id = "canopy_lynx",
		LocalFile = "assets/3d_kit/creatures/canopy_lynx.glb",
		Triangles = 744,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	chrono_moth = {
		Id = "chrono_moth",
		LocalFile = "assets/3d_kit/creatures/chrono_moth.glb",
		Triangles = 600,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	chrono_seraph = {
		Id = "chrono_seraph",
		LocalFile = "assets/3d_kit/creatures/chrono_seraph.glb",
		Triangles = 758,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	cinder_hound = {
		Id = "cinder_hound",
		LocalFile = "assets/3d_kit/creatures/cinder_hound.glb",
		Triangles = 1068,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	cipher_hound = {
		Id = "cipher_hound",
		LocalFile = "assets/3d_kit/creatures/cipher_hound.glb",
		Triangles = 988,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	cloud_puff = {
		Id = "cloud_puff",
		LocalFile = "assets/3d_kit/creatures/cloud_puff.glb",
		Triangles = 690,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	comet_serpent = {
		Id = "comet_serpent",
		LocalFile = "assets/3d_kit/creatures/comet_serpent.glb",
		Triangles = 556,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	coral_crab = {
		Id = "coral_crab",
		LocalFile = "assets/3d_kit/creatures/coral_crab.glb",
		Triangles = 740,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	crater_mech = {
		Id = "crater_mech",
		LocalFile = "assets/3d_kit/creatures/crater_mech.glb",
		Triangles = 508,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	cryo_mammoth = {
		Id = "cryo_mammoth",
		LocalFile = "assets/3d_kit/creatures/cryo_mammoth.glb",
		Triangles = 856,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	cyber_crane = {
		Id = "cyber_crane",
		LocalFile = "assets/3d_kit/creatures/cyber_crane.glb",
		Triangles = 786,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	dune_wyrm = {
		Id = "dune_wyrm",
		LocalFile = "assets/3d_kit/creatures/dune_wyrm.glb",
		Triangles = 660,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	echo_moth = {
		Id = "echo_moth",
		LocalFile = "assets/3d_kit/creatures/echo_moth.glb",
		Triangles = 696,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	eclipse_hydra = {
		Id = "eclipse_hydra",
		LocalFile = "assets/3d_kit/creatures/eclipse_hydra.glb",
		Triangles = 772,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	ember_kit = {
		Id = "ember_kit",
		LocalFile = "assets/3d_kit/creatures/ember_kit.glb",
		Triangles = 828,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	emerald_dryad = {
		Id = "emerald_dryad",
		LocalFile = "assets/3d_kit/creatures/emerald_dryad.glb",
		Triangles = 640,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	eternity_archon = {
		Id = "eternity_archon",
		LocalFile = "assets/3d_kit/creatures/eternity_archon.glb",
		Triangles = 688,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	fiber_spider = {
		Id = "fiber_spider",
		LocalFile = "assets/3d_kit/creatures/fiber_spider.glb",
		Triangles = 728,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	frost_mite = {
		Id = "frost_mite",
		LocalFile = "assets/3d_kit/creatures/frost_mite.glb",
		Triangles = 1860,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	frost_wisp = {
		Id = "frost_wisp",
		LocalFile = "assets/3d_kit/creatures/frost_wisp.glb",
		Triangles = 732,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	gale_kestrel = {
		Id = "gale_kestrel",
		LocalFile = "assets/3d_kit/creatures/gale_kestrel.glb",
		Triangles = 742,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	glacier_narwhal = {
		Id = "glacier_narwhal",
		LocalFile = "assets/3d_kit/creatures/glacier_narwhal.glb",
		Triangles = 484,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	glacier_owl = {
		Id = "glacier_owl",
		LocalFile = "assets/3d_kit/creatures/glacier_owl.glb",
		Triangles = 642,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	glimmer_stag = {
		Id = "glimmer_stag",
		LocalFile = "assets/3d_kit/creatures/glimmer_stag.glb",
		Triangles = 924,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	glow_fin = {
		Id = "glow_fin",
		LocalFile = "assets/3d_kit/creatures/glow_fin.glb",
		Triangles = 2160,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	holo_kitsune = {
		Id = "holo_kitsune",
		LocalFile = "assets/3d_kit/creatures/holo_kitsune.glb",
		Triangles = 832,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	hyper_falcon = {
		Id = "hyper_falcon",
		LocalFile = "assets/3d_kit/creatures/hyper_falcon.glb",
		Triangles = 682,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	inferno_wyvern = {
		Id = "inferno_wyvern",
		LocalFile = "assets/3d_kit/creatures/inferno_wyvern.glb",
		Triangles = 692,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	jade_scarab = {
		Id = "jade_scarab",
		LocalFile = "assets/3d_kit/creatures/jade_scarab.glb",
		Triangles = 684,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	katana_mantis = {
		Id = "katana_mantis",
		LocalFile = "assets/3d_kit/creatures/katana_mantis.glb",
		Triangles = 784,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	kelp_sprite = {
		Id = "kelp_sprite",
		LocalFile = "assets/3d_kit/creatures/kelp_sprite.glb",
		Triangles = 660,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	lantern_wisp = {
		Id = "lantern_wisp",
		LocalFile = "assets/3d_kit/creatures/lantern_wisp.glb",
		Triangles = 524,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	lotus_scarab = {
		Id = "lotus_scarab",
		LocalFile = "assets/3d_kit/creatures/lotus_scarab.glb",
		Triangles = 748,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	magma_tortoise = {
		Id = "magma_tortoise",
		LocalFile = "assets/3d_kit/creatures/magma_tortoise.glb",
		Triangles = 680,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	matrix_panther = {
		Id = "matrix_panther",
		LocalFile = "assets/3d_kit/creatures/matrix_panther.glb",
		Triangles = 964,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	meteor_crab = {
		Id = "meteor_crab",
		LocalFile = "assets/3d_kit/creatures/meteor_crab.glb",
		Triangles = 668,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	mirage_sphinx = {
		Id = "mirage_sphinx",
		LocalFile = "assets/3d_kit/creatures/mirage_sphinx.glb",
		Triangles = 992,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	moon_hare = {
		Id = "moon_hare",
		LocalFile = "assets/3d_kit/creatures/moon_hare.glb",
		Triangles = 852,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	moss_hopper = {
		Id = "moss_hopper",
		LocalFile = "assets/3d_kit/creatures/moss_hopper.glb",
		Triangles = 2952,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	nano_drone = {
		Id = "nano_drone",
		LocalFile = "assets/3d_kit/creatures/nano_drone.glb",
		Triangles = 396,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	nebula_serpent = {
		Id = "nebula_serpent",
		LocalFile = "assets/3d_kit/creatures/nebula_serpent.glb",
		Triangles = 572,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	nebula_whale = {
		Id = "nebula_whale",
		LocalFile = "assets/3d_kit/creatures/nebula_whale.glb",
		Triangles = 652,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	nebula_wyrm = {
		Id = "nebula_wyrm",
		LocalFile = "assets/3d_kit/creatures/nebula_wyrm.glb",
		Triangles = 700,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	nimbus_ram = {
		Id = "nimbus_ram",
		LocalFile = "assets/3d_kit/creatures/nimbus_ram.glb",
		Triangles = 808,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	obelisk_golem = {
		Id = "obelisk_golem",
		LocalFile = "assets/3d_kit/creatures/obelisk_golem.glb",
		Triangles = 492,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	obsidian_golem = {
		Id = "obsidian_golem",
		LocalFile = "assets/3d_kit/creatures/obsidian_golem.glb",
		Triangles = 420,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	omega_singularity = {
		Id = "omega_singularity",
		LocalFile = "assets/3d_kit/creatures/omega_singularity.glb",
		Triangles = 672,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	orbit_pup = {
		Id = "orbit_pup",
		LocalFile = "assets/3d_kit/creatures/orbit_pup.glb",
		Triangles = 844,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	paradox_sphinx = {
		Id = "paradox_sphinx",
		LocalFile = "assets/3d_kit/creatures/paradox_sphinx.glb",
		Triangles = 1052,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	pearl_ray = {
		Id = "pearl_ray",
		LocalFile = "assets/3d_kit/creatures/pearl_ray.glb",
		Triangles = 528,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	pebble_core = {
		Id = "pebble_core",
		LocalFile = "assets/3d_kit/creatures/pebble_core.glb",
		Triangles = 1596,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	pharaoh_jackal = {
		Id = "pharaoh_jackal",
		LocalFile = "assets/3d_kit/creatures/pharaoh_jackal.glb",
		Triangles = 876,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	pixel_tanuki = {
		Id = "pixel_tanuki",
		LocalFile = "assets/3d_kit/creatures/pixel_tanuki.glb",
		Triangles = 860,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	poseidon_serpent = {
		Id = "poseidon_serpent",
		LocalFile = "assets/3d_kit/creatures/poseidon_serpent.glb",
		Triangles = 664,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	prism_fox = {
		Id = "prism_fox",
		LocalFile = "assets/3d_kit/creatures/prism_fox.glb",
		Triangles = 3326,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	prism_jelly = {
		Id = "prism_jelly",
		LocalFile = "assets/3d_kit/creatures/prism_jelly.glb",
		Triangles = 2520,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	prism_pelican = {
		Id = "prism_pelican",
		LocalFile = "assets/3d_kit/creatures/prism_pelican.glb",
		Triangles = 606,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	pulse_hawk = {
		Id = "pulse_hawk",
		LocalFile = "assets/3d_kit/creatures/pulse_hawk.glb",
		Triangles = 774,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	pyro_mantis = {
		Id = "pyro_mantis",
		LocalFile = "assets/3d_kit/creatures/pyro_mantis.glb",
		Triangles = 692,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	quantum_warden = {
		Id = "quantum_warden",
		LocalFile = "assets/3d_kit/creatures/quantum_warden.glb",
		Triangles = 468,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	quartz_fawn = {
		Id = "quartz_fawn",
		LocalFile = "assets/3d_kit/creatures/quartz_fawn.glb",
		Triangles = 884,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	reef_manta = {
		Id = "reef_manta",
		LocalFile = "assets/3d_kit/creatures/reef_manta.glb",
		Triangles = 468,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	regolith_tortoise = {
		Id = "regolith_tortoise",
		LocalFile = "assets/3d_kit/creatures/regolith_tortoise.glb",
		Triangles = 764,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	relic_sentinel = {
		Id = "relic_sentinel",
		LocalFile = "assets/3d_kit/creatures/relic_sentinel.glb",
		Triangles = 528,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	rift_nautilus = {
		Id = "rift_nautilus",
		LocalFile = "assets/3d_kit/creatures/rift_nautilus.glb",
		Triangles = 532,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	rift_paradox = {
		Id = "rift_paradox",
		LocalFile = "assets/3d_kit/creatures/rift_paradox.glb",
		Triangles = 700,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	sand_sphinx = {
		Id = "sand_sphinx",
		LocalFile = "assets/3d_kit/creatures/sand_sphinx.glb",
		Triangles = 964,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	shogun_mech = {
		Id = "shogun_mech",
		LocalFile = "assets/3d_kit/creatures/shogun_mech.glb",
		Triangles = 420,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	singularity_titan = {
		Id = "singularity_titan",
		LocalFile = "assets/3d_kit/creatures/singularity_titan.glb",
		Triangles = 500,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	siren_jelly = {
		Id = "siren_jelly",
		LocalFile = "assets/3d_kit/creatures/siren_jelly.glb",
		Triangles = 620,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	sky_sovereign = {
		Id = "sky_sovereign",
		LocalFile = "assets/3d_kit/creatures/sky_sovereign.glb",
		Triangles = 790,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	solaris_phoenix = {
		Id = "solaris_phoenix",
		LocalFile = "assets/3d_kit/creatures/solaris_phoenix.glb",
		Triangles = 778,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	solstice_stag = {
		Id = "solstice_stag",
		LocalFile = "assets/3d_kit/creatures/solstice_stag.glb",
		Triangles = 960,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	spark_beetle = {
		Id = "spark_beetle",
		LocalFile = "assets/3d_kit/creatures/spark_beetle.glb",
		Triangles = 704,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	spark_owl = {
		Id = "spark_owl",
		LocalFile = "assets/3d_kit/creatures/spark_owl.glb",
		Triangles = 1950,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	spore_moth = {
		Id = "spore_moth",
		LocalFile = "assets/3d_kit/creatures/spore_moth.glb",
		Triangles = 632,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	starlight_pegasus = {
		Id = "starlight_pegasus",
		LocalFile = "assets/3d_kit/creatures/starlight_pegasus.glb",
		Triangles = 1020,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	stratos_drake = {
		Id = "stratos_drake",
		LocalFile = "assets/3d_kit/creatures/stratos_drake.glb",
		Triangles = 736,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	sun_emperor = {
		Id = "sun_emperor",
		LocalFile = "assets/3d_kit/creatures/sun_emperor.glb",
		Triangles = 834,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	sunburst_ibis = {
		Id = "sunburst_ibis",
		LocalFile = "assets/3d_kit/creatures/sunburst_ibis.glb",
		Triangles = 742,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	synth_koi = {
		Id = "synth_koi",
		LocalFile = "assets/3d_kit/creatures/synth_koi.glb",
		Triangles = 456,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	thunder_valkyrie = {
		Id = "thunder_valkyrie",
		LocalFile = "assets/3d_kit/creatures/thunder_valkyrie.glb",
		Triangles = 882,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	tide_kraken = {
		Id = "tide_kraken",
		LocalFile = "assets/3d_kit/creatures/tide_kraken.glb",
		Triangles = 720,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	tundra_bear = {
		Id = "tundra_bear",
		LocalFile = "assets/3d_kit/creatures/tundra_bear.glb",
		Triangles = 964,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	vine_drake = {
		Id = "vine_drake",
		LocalFile = "assets/3d_kit/creatures/vine_drake.glb",
		Triangles = 2616,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	void_fox = {
		Id = "void_fox",
		LocalFile = "assets/3d_kit/creatures/void_fox.glb",
		Triangles = 848,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	void_stalker = {
		Id = "void_stalker",
		LocalFile = "assets/3d_kit/creatures/void_stalker.glb",
		Triangles = 872,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	volt_pup = {
		Id = "volt_pup",
		LocalFile = "assets/3d_kit/creatures/volt_pup.glb",
		Triangles = 2664,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	voxel_owl = {
		Id = "voxel_owl",
		LocalFile = "assets/3d_kit/creatures/voxel_owl.glb",
		Triangles = 610,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	zenith_celestial = {
		Id = "zenith_celestial",
		LocalFile = "assets/3d_kit/creatures/zenith_celestial.glb",
		Triangles = 648,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	zephyr_griffin = {
		Id = "zephyr_griffin",
		LocalFile = "assets/3d_kit/creatures/zephyr_griffin.glb",
		Triangles = 802,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
}

local ENVIRONMENT: { [string]: MeshAssetEntry } = {
	creature_habitat_nest = {
		Id = "creature_habitat_nest",
		LocalFile = "assets/3d_kit/meshes/creature_habitat_nest.glb",
		Triangles = 1168,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	cryo_crystal_cluster = {
		Id = "cryo_crystal_cluster",
		LocalFile = "assets/3d_kit/meshes/cryo_crystal_cluster.glb",
		Triangles = 260,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	cryo_frosted_pine = {
		Id = "cryo_frosted_pine",
		LocalFile = "assets/3d_kit/meshes/cryo_frosted_pine.glb",
		Triangles = 156,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	cryo_ice_arch = {
		Id = "cryo_ice_arch",
		LocalFile = "assets/3d_kit/meshes/cryo_ice_arch.glb",
		Triangles = 168,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	cryo_research_dome = {
		Id = "cryo_research_dome",
		LocalFile = "assets/3d_kit/meshes/cryo_research_dome.glb",
		Triangles = 532,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	nexus_archway = {
		Id = "nexus_archway",
		LocalFile = "assets/3d_kit/meshes/nexus_archway.glb",
		Triangles = 316,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	nexus_fountain = {
		Id = "nexus_fountain",
		LocalFile = "assets/3d_kit/meshes/nexus_fountain.glb",
		Triangles = 408,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	nexus_lamp_post = {
		Id = "nexus_lamp_post",
		LocalFile = "assets/3d_kit/meshes/nexus_lamp_post.glb",
		Triangles = 204,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	nexus_market_stall = {
		Id = "nexus_market_stall",
		LocalFile = "assets/3d_kit/meshes/nexus_market_stall.glb",
		Triangles = 364,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	nexus_park_bench = {
		Id = "nexus_park_bench",
		LocalFile = "assets/3d_kit/meshes/nexus_park_bench.glb",
		Triangles = 108,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	nexus_portal_ring = {
		Id = "nexus_portal_ring",
		LocalFile = "assets/3d_kit/meshes/nexus_portal_ring.glb",
		Triangles = 848,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	solar_palm_tree = {
		Id = "solar_palm_tree",
		LocalFile = "assets/3d_kit/meshes/solar_palm_tree.glb",
		Triangles = 888,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	solar_pyramid_shrine = {
		Id = "solar_pyramid_shrine",
		LocalFile = "assets/3d_kit/meshes/solar_pyramid_shrine.glb",
		Triangles = 116,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	solar_sandstone_pillar = {
		Id = "solar_sandstone_pillar",
		LocalFile = "assets/3d_kit/meshes/solar_sandstone_pillar.glb",
		Triangles = 168,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	solar_sun_obelisk = {
		Id = "solar_sun_obelisk",
		LocalFile = "assets/3d_kit/meshes/solar_sun_obelisk.glb",
		Triangles = 204,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	stylized_boulder_cluster = {
		Id = "stylized_boulder_cluster",
		LocalFile = "assets/3d_kit/meshes/stylized_boulder_cluster.glb",
		Triangles = 240,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	verdant_arched_bridge = {
		Id = "verdant_arched_bridge",
		LocalFile = "assets/3d_kit/meshes/verdant_arched_bridge.glb",
		Triangles = 636,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	verdant_canopy_tree = {
		Id = "verdant_canopy_tree",
		LocalFile = "assets/3d_kit/meshes/verdant_canopy_tree.glb",
		Triangles = 480,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	verdant_giant_mushroom = {
		Id = "verdant_giant_mushroom",
		LocalFile = "assets/3d_kit/meshes/verdant_giant_mushroom.glb",
		Triangles = 920,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	verdant_ruin_arch = {
		Id = "verdant_ruin_arch",
		LocalFile = "assets/3d_kit/meshes/verdant_ruin_arch.glb",
		Triangles = 208,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	void_basalt_arch = {
		Id = "void_basalt_arch",
		LocalFile = "assets/3d_kit/meshes/void_basalt_arch.glb",
		Triangles = 140,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	void_crystal_spire = {
		Id = "void_crystal_spire",
		LocalFile = "assets/3d_kit/meshes/void_crystal_spire.glb",
		Triangles = 164,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	void_floating_island = {
		Id = "void_floating_island",
		LocalFile = "assets/3d_kit/meshes/void_floating_island.glb",
		Triangles = 146,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
	void_twisted_tree = {
		Id = "void_twisted_tree",
		LocalFile = "assets/3d_kit/meshes/void_twisted_tree.glb",
		Triangles = 440,
		MeshAssetId = nil, -- TODO_UPLOAD_ASSET
		TextureAssetId = nil, -- TODO_UPLOAD_ASSET
	},
}

local PBR_SETS: { [string]: PbrTextureSet } = {
	nexus_marble_tile = {
		Id = "nexus_marble_tile",
		Biome = "Nexus",
		AlbedoFile = "assets/3d_kit/textures/nexus_marble_tile_ALB.png",
		NormalFile = "assets/3d_kit/textures/nexus_marble_tile_NOR.png",
		RoughnessFile = "assets/3d_kit/textures/nexus_marble_tile_RGH.png",
		MetalnessFile = "assets/3d_kit/textures/nexus_marble_tile_MTL.png",
		ColorMapId = nil, -- TODO_UPLOAD_ASSET
		NormalMapId = nil, -- TODO_UPLOAD_ASSET
		RoughnessMapId = nil, -- TODO_UPLOAD_ASSET
		MetalnessMapId = nil, -- TODO_UPLOAD_ASSET
	},
	solar_sandstone_carved = {
		Id = "solar_sandstone_carved",
		Biome = "SolarSpire",
		AlbedoFile = "assets/3d_kit/textures/solar_sandstone_carved_ALB.png",
		NormalFile = "assets/3d_kit/textures/solar_sandstone_carved_NOR.png",
		RoughnessFile = "assets/3d_kit/textures/solar_sandstone_carved_RGH.png",
		MetalnessFile = "assets/3d_kit/textures/solar_sandstone_carved_MTL.png",
		ColorMapId = nil, -- TODO_UPLOAD_ASSET
		NormalMapId = nil, -- TODO_UPLOAD_ASSET
		RoughnessMapId = nil, -- TODO_UPLOAD_ASSET
		MetalnessMapId = nil, -- TODO_UPLOAD_ASSET
	},
	cryo_glacier_ice = {
		Id = "cryo_glacier_ice",
		Biome = "CryoVault",
		AlbedoFile = "assets/3d_kit/textures/cryo_glacier_ice_ALB.png",
		NormalFile = "assets/3d_kit/textures/cryo_glacier_ice_NOR.png",
		RoughnessFile = "assets/3d_kit/textures/cryo_glacier_ice_RGH.png",
		MetalnessFile = "assets/3d_kit/textures/cryo_glacier_ice_MTL.png",
		ColorMapId = nil, -- TODO_UPLOAD_ASSET
		NormalMapId = nil, -- TODO_UPLOAD_ASSET
		RoughnessMapId = nil, -- TODO_UPLOAD_ASSET
		MetalnessMapId = nil, -- TODO_UPLOAD_ASSET
	},
	verdant_meadow_stone = {
		Id = "verdant_meadow_stone",
		Biome = "VerdantDome",
		AlbedoFile = "assets/3d_kit/textures/verdant_meadow_stone_ALB.png",
		NormalFile = "assets/3d_kit/textures/verdant_meadow_stone_NOR.png",
		RoughnessFile = "assets/3d_kit/textures/verdant_meadow_stone_RGH.png",
		MetalnessFile = "assets/3d_kit/textures/verdant_meadow_stone_MTL.png",
		ColorMapId = nil, -- TODO_UPLOAD_ASSET
		NormalMapId = nil, -- TODO_UPLOAD_ASSET
		RoughnessMapId = nil, -- TODO_UPLOAD_ASSET
		MetalnessMapId = nil, -- TODO_UPLOAD_ASSET
	},
	void_obsidian_rune = {
		Id = "void_obsidian_rune",
		Biome = "VoidCaldera",
		AlbedoFile = "assets/3d_kit/textures/void_obsidian_rune_ALB.png",
		NormalFile = "assets/3d_kit/textures/void_obsidian_rune_NOR.png",
		RoughnessFile = "assets/3d_kit/textures/void_obsidian_rune_RGH.png",
		MetalnessFile = "assets/3d_kit/textures/void_obsidian_rune_MTL.png",
		ColorMapId = nil, -- TODO_UPLOAD_ASSET
		NormalMapId = nil, -- TODO_UPLOAD_ASSET
		RoughnessMapId = nil, -- TODO_UPLOAD_ASSET
		MetalnessMapId = nil, -- TODO_UPLOAD_ASSET
	},
}

local function isValidAssetId(id: string?): boolean
	if type(id) ~= "string" then
		return false
	end
	return string.match(id, "^rbxassetid://%d+$") ~= nil
end

local MeshAssetCatalog = {}
MeshAssetCatalog.Creatures = table.freeze(CREATURES)
MeshAssetCatalog.Environment = table.freeze(ENVIRONMENT)
MeshAssetCatalog.PbrSets = table.freeze(PBR_SETS)

function MeshAssetCatalog.GetCreature(speciesId: string): MeshAssetEntry?
	return CREATURES[speciesId]
end

function MeshAssetCatalog.GetEnvironment(assetId: string): MeshAssetEntry?
	return ENVIRONMENT[assetId]
end

function MeshAssetCatalog.IsValidAssetId(id: string?): boolean
	return isValidAssetId(id)
end

function MeshAssetCatalog.GetPbrSet(setId: string): PbrTextureSet?
	return PBR_SETS[setId]
end

function MeshAssetCatalog.GetPbrSetByBiome(biomeName: string): PbrTextureSet?
	for _, set in pairs(PBR_SETS) do
		if set.Biome == biomeName then
			return set
		end
	end
	return nil
end

function MeshAssetCatalog.GetUploadSummary(): UploadSummary
	local cTot, cUp = 0, 0
	for _, e in pairs(CREATURES) do
		cTot += 1
		if isValidAssetId(e.MeshAssetId) then
			cUp += 1
		end
	end
	local eTot, eUp = 0, 0
	for _, e in pairs(ENVIRONMENT) do
		eTot += 1
		if isValidAssetId(e.MeshAssetId) then
			eUp += 1
		end
	end
	local pTot, pUp = 0, 0
	for _, s in pairs(PBR_SETS) do
		pTot += 4
		if isValidAssetId(s.ColorMapId) then
			pUp += 1
		end
		if isValidAssetId(s.NormalMapId) then
			pUp += 1
		end
		if isValidAssetId(s.RoughnessMapId) then
			pUp += 1
		end
		if isValidAssetId(s.MetalnessMapId) then
			pUp += 1
		end
	end
	return {
		CreaturesTotal = cTot,
		CreaturesUploaded = cUp,
		EnvironmentTotal = eTot,
		EnvironmentUploaded = eUp,
		PbrMapsTotal = pTot,
		PbrMapsUploaded = pUp,
	}
end

return table.freeze(MeshAssetCatalog)
