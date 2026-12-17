{ pkgs, vars, ... }:

let
  media-sort = pkgs.callPackage ../common/media-sort.nix {};

  tank-sort = pkgs.writeShellScriptBin "tank-sort" ''
	set -euo pipefail  # Exit on any error

	# variables
	export PATH=/run/wrappers/bin:/run/current-system/sw/bin:$PATH
	temp_mount="$(mktemp -d)"
	rclone_remote="seedbox:"
	extensions="mp4,m4v,mkv"
	state_file="$HOME/.cache/tank-sort.cache"
	destination_tvshows="/tank/media/videos/television"
	template_tvshows="{{ .Name }}/{{ .Name }} S{{ printf \"%02d\" .Season }}E{{ printf \"%02d\" .Episode }}{{ if ne .ExtraEpisode -1 }}-{{ printf \"%02d\" .ExtraEpisode }}{{end}}.{{ .Ext }}"
	destination_movies="/tank/media/videos/movies"
	template_movies="{{ .Name }} ({{ .Year }})/{{ .Name }}.{{ .Ext }}"

	# Cleanup function
	cleanup() {
	  echo "Cleaning up..."
	  if [ -n "''${RCLONE_PID:-}" ]; then
	    kill "$RCLONE_PID" 2>/dev/null || true
	    wait "$RCLONE_PID" 2>/dev/null || true
	  fi
	  if mountpoint -q "$temp_mount" 2>/dev/null; then
		fusermount -uz "$temp_mount" 2>/dev/null || true
	  fi
	  if [ -d "$temp_mount" ]; then
		rmdir "$temp_mount" 2>/dev/null || true
	  fi
	}
	trap cleanup EXIT

	# check for changes on remote
	current_hash="$(${pkgs.rclone}/bin/rclone --config /home/${vars.user.username}/.config/rclone/rclone.conf lsjson "$rclone_remote" \
	  --include "*.{''${extensions}}" \
	  | ${pkgs.jq}/bin/jq -S '.[] | {Path, Size, ModTime}' \
	  | sort \
	  | sha256sum | cut -d' ' -f1)"
	if [ -f "$state_file" ]; then
	  previous_hash="$(cat "$state_file")"
	else
	  previous_hash=""
	fi

	if [ "$current_hash" = "$previous_hash" ]; then
	  echo "No changes detected in remote. Exiting."
	  exit 0
	fi

	echo "Changes detected. Proceeding..."

	# mount remote
	echo "Mounting rclone remote..."
	${pkgs.rclone}/bin/rclone mount "$rclone_remote" "$temp_mount" --vfs-cache-mode writes &
	${pkgs.rclone}/bin/rclone mount \
	  "$rclone_remote" \
	  "$temp_mount" \
	  --vfs-cache-mode writes &
	RCLONE_PID=$!

	# Wait for mount to be ready
	echo "Waiting for mount to be ready..."
	mounted=0
	for i in {1..30}; do
	  if mountpoint -q "$temp_mount"; then
	    mounted=1
	    break
	  fi
	  sleep 1
	done
	if [ "$mounted" -eq 0 ]; then
	  echo "ERROR: rclone mount never became available"
	  exit 1
	fi

	# sorting process
	echo "Starting media sort..."
	${media-sort}/bin/media-sort \
	  --action copy \
	  --concurrency 1 \
	  --accuracy-threshold 90 \
	  --tv-dir "$destination_tvshows" \
	  --movie-dir "$destination_movies" \
	  --tv-template "$template_tvshows" \
	  --movie-template "$template_movies" \
	  --recursive \
	  --overwrite-if-larger \
	  --extensions "$extensions" \
	  "$temp_mount"

    # update state file
    echo "$current_hash" > "$state_file"

	# git tank logger
	tank-log

	echo "Media sort completed successfully"
  '';
in {
  environment.systemPackages = [ tank-sort media-sort ];

  systemd.services.tank-sort = {
    description = "Sort media from rclone remote";
    serviceConfig = {
      Type = "oneshot";
      User = vars.user.username;
      ExecStart = "${tank-sort}/bin/tank-sort";
      Environment = [
        "PATH=/run/wrappers/bin:/run/current-system/sw/bin"
        "HOME=/home/${vars.user.username}"
        ];
    };
  };

  systemd.timers.tank-sort = {
    description = "Run tank-sort every 4 hours";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 00/4:00:00";
      Persistent = true;
    };
  };
  programs.fuse.enable = true;
}
