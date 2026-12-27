_: {
  darwin = {
    system = [
      (_: {
        homebrew.casks = ["karabiner-elements"];
      })
    ];
  };

  home = [
    (_: {
      # Karabiner watches this directory, so link the directory rather than the JSON file.
      xdg.configFile."karabiner".source = ./config;
    })
  ];
}
