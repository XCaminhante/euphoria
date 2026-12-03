#!/bin/bash
## This script is dedicated to the public domain.
## This dedication means that anyone is free to use, modify, distribute, and build upon this software
##   without any restrictions. I relinquish all rights to this software in order to contribute to the
##   open source and free software communities and promote innovation.
[[ $1 == "--debug" ]] && { DEBUG=1; shift; }
function usage { cat <<'END'
lit.sh <file1.lit> [file2.lit ...]
A literate programming tool
END
}
function funcPrologue { local name="$1"; cat <<END
function $name { local identation="\$1"; local mode="\$2"; local lineEnding="\$3";
END
}
function funcEpilogue { cat <<END
}
END
}
function docNodePrologue { cat <<'END'
if [[ $mode = "doc" ]]; then cat <<DOCBLOCK
END
}
function codeNodePrologue { cat <<'END'
cat <<CODEBLOCK
END
}
function docNodeEpilogue { cat <<'END'
DOCBLOCK
fi
END
}
function codeNodeEpilogue { cat <<'END'
CODEBLOCK
END
}
function shellEscape { echo "$@" | sed -r 's_(\$)_\\\1_g;'; }
function _node { local name="$1";
_endNode; openNode=1; funcPrologue "$name";
}
function _codeMode {
if [[ $mode != "code" ]] && [[ $emitted != 0 ]]; then docNodeEpilogue; emitted=0; fi
mode=code;
}
function _docMode {
if [[ $mode != "doc" ]] && [[ $emitted != 0 ]]; then codeNodeEpilogue; emitted=0; fi
mode=doc;
}
function _emit {
if [[ $emitted == 0 ]]; then "${mode}NodePrologue"; emitted=1; fi;
echo "\${identation}$@\${lineEnding}";
}
function _endNode {
if [[ $openNode == 1 ]]; then "${mode}NodeEpilogue"; funcEpilogue; fi
openNode=0; mode=''; emitted=0;
}
function _invoke { local func="$1"; local indentation="$2"; local lineEnding="$3";
if [[ $emitted == 0 ]]; then "${mode}NodePrologue"; emitted=1; fi; cat <<END
\$($func "\${identation}$indentation" \$mode "$lineEnding\${lineEnding}")
END
}
function _tangle { local func="$1"; local file="$2"; _endNode; cat <<END
$func '' code > "$file"
echo "Tangling *${func}* to *${file}*"
END
}
function _weave { local func="$1"; local file="$2"; _endNode; cat <<END
$func '' doc > "$file"
echo "Weaving *${func}* to *${file}*"
END
}
function _inline { local name="$1"; local expr="$2"; cat <<END
function ${name} { echo -n "${expr}"; }
END
}
function _include { local file="$1"; cat <<END
eval "\$(eval "\$(process "${file}")")"
END
}
function _pushd { local dir="$1"; cat <<END
pushd "$dir" >/dev/null;
END
}
function _popd { cat <<END
popd >/dev/null;
END
}
function _quote { echo "'"; }
function process { local file="$1"; local dir="$(dirname "$(realpath "$file")")";
  sed -r '1 i _pushd "'"${dir}"'";
/^@[^ ]+/ s/'"'"'/'"'"'"'"'"'"'"'"'/g; s_\\_\\\\_g;
s/^@doc/_docMode;/g; s/^@code/_codeMode;/g;
s/^@node ([A-Za-z_][A-Za-z0-9_-]*)$/_node \1;_codeMode;/g; s/^@inline ([A-Za-z_][A-Za-z0-9_-]*) "(.*)"$/_inline \1 '"'"'\2'"'"';/g;
s/^@tangle ([A-Za-z_][A-Za-z0-9_-]*) "(.+)"$/_tangle \1 '"'"'\2'"'"';/g; s/^@weave ([A-Za-z_][A-Za-z0-9_-]*) "(.+)"$/_weave \1 '"'"'\2'"'"';/g;
s/^@include "(.+)"$/_include '"'"'\1'"'"';/g;
s/@\|([A-Za-z_][A-Za-z0-9_-]*)\|/$(\1)/g;
s/^([^@]*)@<([A-Za-z_][A-Za-z0-9_-]*)>(.*)$/_invoke \2 '"'"'\1'"'"' '"'"'\3'"'"';/g;
/^[^_]/ s_(\$|"|`)_\\\1_g; /^[^_]/ s/$/";/g; /^[^_]/ s/^/_emit "/g;
$ a _endNode; _popd;' "$file"
}
[[ $# -eq 0 ]] && usage
for f; do
  [[ -e $f ]] || { echo "File *${f}* not found"; exit 1; }
  echo "Compiling *${f}*"
  if [[ $DEBUG ]]; then eval "$(process "$f")"
  else eval "$(eval "$(process "$f")")"; fi
done
