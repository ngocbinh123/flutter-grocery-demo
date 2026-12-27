{{flutter_js}}
{{flutter_build_config}}

// All files come from the folder of the page, so the app also works in a subfolder and without other hosts.
_flutter.loader.load({
  config: { canvasKitVariant: "full", canvasKitBaseUrl: "canvaskit/" },
  onEntrypointLoaded: async (engine) => {
    const app = await engine.initializeEngine();
    await app.runApp();
    document.getElementById("wait")?.remove();
  },
});
