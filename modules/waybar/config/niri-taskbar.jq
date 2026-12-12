def icon:
  (.app_id // "" | ascii_downcase)
  | if startswith("foot") then ""
    elif startswith("kitty") then "󰄛"
    elif test("neovide") then ""
    elif test("firefox") then ""
    elif test("discord|vesktop") then ""
    elif test("dolphin|nautilus|files") then ""
    elif test("mpv|vlc") then ""
    else ""
    end;

def window_label:
  if .is_focused then "<span fgcolor=\"#@blue@\" weight=\"bold\">\(icon)</span>"
  else "<span fgcolor=\"#@fgDim@\">\(icon)</span>"
  end;

def group_label:
  map(window_label) | join(" ");

def render:
  .workspace_id as $workspace_id
  | [.windows[] | select($workspace_id != null and .workspace_id == $workspace_id)] as $windows
  | ($windows
      | map(select(.layout.pos_in_scrolling_layout != null))
      | group_by(.layout.pos_in_scrolling_layout[0])
      | map(sort_by(.layout.pos_in_scrolling_layout[1]) | group_label)) as $columns
  | ($windows
      | map(select(.is_floating))
      | sort_by(.layout.tile_pos_in_workspace_view)
      | group_label) as $floating
  | ($columns + [$floating]
      | map(select(. != ""))
      | join(" <span fgcolor=\"#@border@\">│</span> ")) as $text
  | {text: $text, class: (if $text == "" then ["empty"] else [] end)};

def update($event):
  if $event.WorkspacesChanged then
    .workspace_id = ($event.WorkspacesChanged.workspaces | map(select(.is_focused)) | first | .id)
  elif $event.WorkspaceActivated.focused then
    .workspace_id = $event.WorkspaceActivated.id
  elif $event.WindowsChanged then
    .windows = INDEX($event.WindowsChanged.windows[]; .id)
  elif $event.WindowOpenedOrChanged then
    $event.WindowOpenedOrChanged.window as $window
    | if $window.is_focused then .windows[].is_focused = false else . end
    | .windows[$window.id | tostring] = $window
  elif $event.WindowClosed then
    del(.windows[$event.WindowClosed.id | tostring])
  elif $event.WindowFocusChanged then
    .windows |= map_values(.is_focused = (.id == $event.WindowFocusChanged.id))
  elif $event.WindowLayoutsChanged then
    reduce $event.WindowLayoutsChanged.changes[] as [$id, $layout]
      (.; .windows[$id | tostring].layout = $layout)
  else
    .
  end;

foreach inputs as $event (
  {workspace_id: null, windows: {}};
  update($event)
    | .previous = .rendered
    | .rendered = render;
  select(.rendered != .previous) | .rendered
)
