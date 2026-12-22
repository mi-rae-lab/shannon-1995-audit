import ShannonExact
import ShannonAnalytic

/-!
Read explicit proposition binders and direct references to other listed theorems
from Lean's environment. Occurrence after beta reduction is a syntactic check.
It does not decide whether a hypothesis is logically necessary.
-/
open Lean Meta Elab Command

run_cmd do
  let env ← getEnv
  let lines := (← IO.FS.readFile "Check.lean").splitOn "\n" ++
    (← IO.FS.readFile "CheckAnalytic.lean").splitOn "\n"
  let names := (lines.filter (·.startsWith "#print axioms ")).map
    fun line => (line.drop "#print axioms ".length).toString.toName
  for decl in names do
    let some (.thmInfo thm) := env.find? decl | throwError "Missing theorem {decl}"
    let refs := thm.value.getUsedConstants
    let deps := (names.filter (refs.contains ·)).map Name.toString
    liftTermElabM do
      forallTelescope thm.type fun xs _ => do
        let pf ← Core.betaReduce (mkAppN thm.value xs)
        let mut hyps : Array Json := #[]
        for x in xs do
          let ctx ← x.fvarId!.getDecl
          if ctx.binderInfo.isExplicit && (← isProp ctx.type) then
            hyps := hyps.push <| Json.mkObj [
              ("name", toJson ctx.userName.toString),
              ("occurs", toJson (pf.containsFVar x.fvarId!))]
        IO.println (Json.mkObj [
          ("name", toJson decl.toString), ("hypotheses", toJson hyps),
          ("direct_dependencies", toJson deps)]).compress
