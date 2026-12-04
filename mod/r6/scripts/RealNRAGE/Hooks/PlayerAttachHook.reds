import RealNRAGE.Nemesis.*

// V is in the world (new game or a loaded save): start the nemesis clock. One hook per file.
@wrapMethod(PlayerPuppet)
protected cb func OnGameAttached() -> Bool {
  let r = wrappedMethod();
  let director = NemesisDirector.Get(this.GetGame());
  if IsDefined(director) {
    director.EnsureTicking();
  }
  return r;
}
