#!/usr/bin/env bash
# Setup spec-coding skills for Claude Code
# Run once per machine: ./scripts/setup-skills.sh
set -euo pipefail

SKILLS_DIR="${HOME}/.claude/skills"
PROJECT_SKILLS="$(cd "$(dirname "$0")/.." && pwd)/skills"

echo "== Spec Coding Skill Setup =="
echo "Project: ${PROJECT_SKILLS}"
echo "Target:  ${SKILLS_DIR}"
echo ""

mkdir -p "${SKILLS_DIR}"

count=0
for skill_dir in "${PROJECT_SKILLS}"/*/; do
    skill_name="$(basename "${skill_dir}")"
    target="${SKILLS_DIR}/${skill_name}"

    if [ -L "${target}" ]; then
        current="$(readlink "${target}")"
        if [ "${current}" = "${skill_dir}" ]; then
            echo "  OK   ${skill_name} (already linked)"
            continue
        else
            echo "  FIX  ${skill_name} (repointing: ${current} → ${skill_dir})"
            rm "${target}"
        fi
    elif [ -e "${target}" ]; then
        echo "  SKIP ${skill_name} (non-symlink exists at ${target})"
        continue
    fi

    ln -s "${skill_dir}" "${target}"
    echo "  LINK ${skill_name}"
    ((count++))
done

echo ""
echo "Done. ${count} skills registered."
echo "Verify: ls ${SKILLS_DIR}/spec-*"
