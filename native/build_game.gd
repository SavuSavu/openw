extends SceneTree
func _initialize():
	var builder := PurrBuild.new()
	var ok := builder.run(true)
	for issue in builder.diagnostics:
		printerr(PurrDock.line_of(issue))
	if not ok: printerr(builder.output)
	quit(0 if ok else 1)
