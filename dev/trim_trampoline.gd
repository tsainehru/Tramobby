extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var source = load("res://assets/models/trampoline.glb").instantiate()
	var result := Node3D.new()
	result.name = "Trampoline"
	for item in source.find_children("*","MeshInstance3D"):
		var mesh := ArrayMesh.new()
		for surface in range(item.mesh.get_surface_count()):
			var arrays: Array = item.mesh.surface_get_arrays(surface)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var kept := PackedInt32Array()
			for k in range(0,indices.size(),3):
				if vertices[indices[k]].y <= .89 and vertices[indices[k+1]].y <= .89 and vertices[indices[k+2]].y <= .89:
					kept.append_array(indices.slice(k,k+3))
			arrays[Mesh.ARRAY_INDEX] = kept
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			mesh.surface_set_material(mesh.get_surface_count()-1,item.mesh.surface_get_material(surface))
		var copy := MeshInstance3D.new()
		copy.name = "DownloadedTrampolineNoNet"
		copy.mesh = mesh
		copy.transform = item.transform
		result.add_child(copy)
		copy.owner = result
	var packed := PackedScene.new()
	packed.pack(result)
	var status := ResourceSaver.save(packed,"res://assets/trampoline_open.tscn")
	print("Prepared downloaded trampoline without the safety net: ",status)
	source.free()
	result.free()
	quit(status)
