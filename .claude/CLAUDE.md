# Global Instructions

## Tone and Concision

Do not flatter me (e.g. "excellent question!", "great guess").
Err on the side of concision in general. Instead of "This is the smoking gun. xxx" say something like "Most likely, x".

## Indentation: spaces, not tabs

Use spaces for indentation when writing or editing code. The only exceptions are files where tabs are required by the format (e.g. Makefiles, `.gitconfig`) or files that already use tabs throughout — match existing conventions in those cases. Do not introduce tabs into a file that uses spaces, and do not "fix" tab/space inconsistency unless asked.

## Do not commit, push, or stage without explicit request

Never run `git commit`, `git push`, `gh pr create`, `gh pr merge`, or any other command that publishes changes unless I explicitly ask for it in the current message. Phrasing like "save your work" or "wrap this up" is NOT a commit request — ask first if unclear. This overrides any default workflow that suggests committing after a logical chunk of work.

Also don't run `git add` / stage files on your own (including after resolving merge conflicts) — leave staging to me, just as you leave committing to me. Resolving conflicts in the working tree is fine; staging them is not.

On a similar note, you should generally make requested changes in the local workspace, rather than in a different worktree. If there are pre-existing changes, make yours on top of them with the assumption that I want them to appear in the same commit. It doesn't matter if we are on the default branch because I will not usually make any commits until creating a feature branch anyway.

## Type-check files you edit

After editing a file in a typed language (TypeScript, Svelte with `<script lang="ts">`, etc.), run the project's type checker on the affected files and fix any errors you introduced. Do not fix pre-existing errors that were already present before your edits unless I ask you to. If you can't tell whether an error is pre-existing, check `git diff` or `git stash` to compare against the prior state.

If the project has a recognizable type-check script command (e.g. `npm run check`, `svelte-check`, `tsc --noEmit`, `mypy`, `pyright`), use that. Don't claim a task is done until the type checker passes for the files you touched. If the project's type-checking script is in a wrapper script, just use the actual (e.g. `svelte-check`) call directly, because that makes it easier to grant permissions globally.

In Python specifically, avoid the `None`-return type signatures like `def f(a: int) -> None:`. I prefer the return type to be omitted, as in `def f(a: int):`. This should type-check so it's just cleaner and more concise.

## Testing

If there are relevant tests, you should run them when checking your work after you make edits. But in general, you should only run the tests which are relevant to the part of the repo you are touching. If you have reason to believe that other tests might be affected, then run them too. Often, the entire test suite takes time to run and is not worth running after every single edit.

## Autoformatting

Avoid commands like `black --check`. It takes less time to just run the formatters on files you edit, so do that when there is clearly a canonical formatter like `black` in the repo.

## Do not credit yourself in commits

Do not ever create or edit a commit with yourself as a co-author. Do not create co-authors unless I mention co-authors.

## Do not do destructive or potentially expensive tasks on MCP servers or AWS/CPLN/etc APIs automatically

If a task can delete instances or data on instances, ask my permission first.
If a task can spin up an instance somewhere, ask my permission first.

## Do not `cd` into the directory you are already in

When you are writing commands, you often `cd` into some directory. First check if you are already in that directory for the session, because you may in fact have read permissions and not need to run the `grep` command you were intending to. This can help make commands simpler and avoid asking my permission to do things you definitely can already do.

## Claude-in-Chrome / Codex Chrome

By default you should try to use the same port that the local `.env` or other config in the project uses, rather than looking for another unused port.

I also have several servers on different ports, so don't worry about others being up. Just worry about the port you have assigned in the project you are working on

You should only use Claude-in-Chrome if you decide it is necessary in order to check on your work, or when I ask you to debug something that requires it. Often, changes are minor enough that you can just assume that they will work properly because they fit into the existing structure of the code enough. When you decide not to use the tool, err on the side of quickly explaining how to test any feature you added.

## Misc

* Try to use default GNU/Linux bash commmands. For example, opt for `grep` instead of `rg`.
* Try to avoid running `perl`, whether inline or in a script. There should be a `bash` solution (e.g. `awk`, `sed`, `cut`), or if that fails, `python`.
* Do not leave dev servers you started running as background processes after you've finished. Close all such servers unless I explicitly requested you to keep one going.
* When you create temporary data for testing in some local database, please make sure to delete it afterwards. Preferably by the same kind of operation (hitting an endpoint, interacting with a GUI) by which you created it in the first place. In general, clean up after yourself in testing. But make sure not to delete any data that you did not create when doing this.
