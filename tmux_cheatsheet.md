## TMUX

Our tmux setup has the concept of sticky keys wherein by pressing the `bind-key` once (in our case `CTRL+SPC`), we can then repeatedly press the required action key (within 1s to repeat the action). 

- `bind-key d` for detaching from the session
- `bind-key l` for moving between last two windows, `bind-key L` for moving between sessions
- `bind-key $` for renaming session
- `bind-key ,` for renaming window
- `bind-key &` for killing a window
- `tmux a` when run from shell attaches to a given active session
- `bind-key w` for switching between windows/sessions
- `ctrl+space` as the bind key
- `bind-key ctrl+s` for saving tmux state
- `bind-key ctrl+r` for restoring tmux state
- `bind-key s` for switching between sessions
- `bind-key c` for new window
- `bind-key C` for new session
- `bind-key n` cycle window within session
- `bind-key N` cycle window across sessions (same for p & P for previous window)
- `bind-key |` for creating a vertical pane
- `bind-key -` for creating a horizontal pane
- `bind-key CMD+arrow_keys` to resize panel
- `bind-key shift-left` for moving a window left (swapping it with its left neighbour; same for right)
- `bind-key r` reload Tmux conf
