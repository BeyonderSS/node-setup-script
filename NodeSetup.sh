#!/bin/bash

# Exit immediately if a command exits with a non-zero status.
set -e

# --- Cleanup Function ---
# This function is called if any command fails, to clean up created files/directories.
cleanup() {
  echo ""
  echo "❌ An error occurred during setup. Cleaning up..."
  # Safely return to the initial directory
  cd "${initial_dir}" 2>/dev/null
  # If the project directory was created, remove it
  if [ -n "$projectName" ] && [ -d "$projectName" ]; then
    echo "   - Removing project directory: '$projectName'"
    rm -rf "$projectName"
  fi
  echo "   - Cleanup complete."
}

# Trap errors and call the cleanup function
trap cleanup ERR

# --- Configuration ---
# Default developer info (can be overridden or modified)
DEFAULT_DEV_NAME="Puneet Bhardwaj"
DEFAULT_GITHUB_USER="BeyonderSS"
DEFAULT_LINKEDIN_USER="puneet-bhardwaj-ss"
DEFAULT_ASCII_ART="░▒▓███████▓▒░  ░▒▓████████▓▒░ ░▒▓█▓▒░░▒▓█▓▒░  ░▒▓██████▓▒░  ░▒▓███████▓▒░  ░▒▓███████▓▒░  ░▒▓████████▓▒░ ░▒▓███████▓▒░  \n░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░        ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░        ░▒▓█▓▒░░▒▓█▓▒░ \n░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░        ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░        ░▒▓█▓▒░░▒▓█▓▒░ \n░▒▓███████▓▒░  ░▒▓██████▓▒░    ░▒▓██████▓▒░  ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓██████▓▒░   ░▒▓███████▓▒░  \n░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░           ░▒▓█▓▒░     ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░        ░▒▓█▓▒░░▒▓█▓▒░ \n░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░           ░▒▓█▓▒░     ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░        ░▒▓█▓▒░░▒▓█▓▒░ \n░▒▓███████▓▒░  ░▒▓████████▓▒░    ░▒▓█▓▒░      ░▒▓██████▓▒░  ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓███████▓▒░  ░▒▓████████▓▒░ ░▒▓█▓▒░░▒▓█▓▒░ \n                                                                                                                        \n                                                                                                                        "

# --- Template Configuration ---
TEMPLATES_DIR="/home/beyonder/builds/bluecs/NodeSetupTemplates"

# --- Helper Functions ---
create_file_from_template() {
    local template_name="$1"
    local output_path="$2"
    local template_path="$TEMPLATES_DIR/$template_name"

    echo "  - Creating $output_path from template..."
    mkdir -p "$(dirname "$output_path")"

    sed -e 's#${projectName}#'"$projectName"'#g' \
        -e 's#${DEFAULT_DEV_NAME}#'"$DEFAULT_DEV_NAME"'#g' \
        -e 's#${DEFAULT_GITHUB_USER}#'"$DEFAULT_GITHUB_USER"'#g' \
        -e 's#${DEFAULT_LINKEDIN_USER}#'"$DEFAULT_LINKEDIN_USER"'#g' \
        "$template_path" > "$output_path"
}

create_file_from_template_no_subst() {
    local template_name="$1"
    local output_path="$2"
    local template_path="$TEMPLATES_DIR/$template_name"

    echo "  - Creating $output_path from template..."
    mkdir -p "$(dirname "$output_path")"
    cat "$template_path" > "$output_path"
}

# --- Main Script ---

# Prompt for project name
read -p "Enter your project name: " projectName
initial_dir=$(pwd)

# Validate project name
if [[ -z "$projectName" ]]; then
  echo "❌ Error: Project name cannot be empty."
  exit 1
fi

if [ -d "$projectName" ]; then
    echo "❌ Error: Directory '$projectName' already exists. Please remove it or choose a different name."
    exit 1
fi

echo "🚀 Bootstrapping project '$projectName'…"

# Create project root folder and navigate into it
mkdir "$projectName" && cd "$projectName"
echo "  - Created project root: $PWD"

# Initializing project in the root directory.

# Initialize Node.js project
echo "  - Initializing npm project…"
npm init -y > /dev/null

# Configure package.json
echo "  - Configuring package.json…"
npm pkg set type="module" > /dev/null
npm pkg set scripts.start="node src/index.js" > /dev/null
npm pkg set scripts.dev="nodemon src/index.js" > /dev/null
npm pkg set scripts.lint="eslint ." > /dev/null
npm pkg set scripts.test="jest" > /dev/null

# Install dependencies
echo "  - Installing runtime dependencies…"
npm install express mongoose dotenv cors chalk moment-timezone swagger-jsdoc swagger-ui-express @aws-sdk/client-secrets-manager > /dev/null
echo "  - Installing development dependencies…"
npm install -D nodemon eslint prettier jest @jest/globals eslint-config-prettier > /dev/null

# Create folder structure
echo "  - Creating standard directory structure…"
mkdir -p src/{config,controllers,middlewares,models,routes,services,utils,tests} public

# --- Create Configuration Files ---

create_file_from_template "env.template" ".env"
create_file_from_template "env.template" ".env.example"
create_file_from_template_no_subst "gitignore.template" ".gitignore"
create_file_from_template "eslintrc.json.template" ".eslintrc.json"
create_file_from_template_no_subst "prettierrc.template" ".prettierrc"
create_file_from_template "swagger.js.template" "src/config/swagger.js"
create_file_from_template_no_subst "secrets.js.template" "src/config/secrets.js"

create_file_from_template "public.config.json.template" "public/config.json"


# --- Create Source Code Files ---

create_file_from_template "index.js.template" "src/index.js"
create_file_from_template_no_subst "database.js.template" "src/config/database.js"
create_file_from_template_no_subst "appLogger.js.template" "src/utils/appLogger.js"
create_file_from_template_no_subst "asciiLogger.js.template" "src/utils/asciiLogger.js"
create_file_from_template_no_subst "hello.route.js.template" "src/routes/hello.route.js"
create_file_from_template_no_subst "routes.index.js.template" "src/routes/index.js"
create_file_from_template "hello.controller.js.template" "src/controllers/hello.controller.js"
create_file_from_template "README.md.template" "README.md"


# --- Git and GitHub Integration ---
echo ""
read -p "Initialize a Git repository and create a GitHub repo? (y/n): " initGit

if [[ "$initGit" == "y" || "$initGit" == "Y" ]]; then
  if ! command -v gh &> /dev/null;
    then
    echo "❌ Error: The GitHub CLI ('gh') is not installed. Please install it to use this feature."
  elif ! command -v jq &> /dev/null;
    then
    echo "❌ Error: 'jq' is not installed. Please install it to use the interactive team selection."
  else
    echo "  - Initializing Git repository..."
    git init -b main
    
    # --- Organization Selection ---
    echo "  - Fetching your organizations..."
    mapfile -t orgs < <(gh org list)
    user_login=$(gh api user --jq .login)
    orgs+=("$user_login (Personal Account)")

    echo "  - Select the organization for the repository:"
    select org_with_type in "${orgs[@]}"; do
      if [ -n "$org_with_type" ]; then
        # Remove the type part for the actual org name
        githubOrg=$(echo "$org_with_type" | awk '{print $1}')
        echo "  - You selected: $githubOrg"
        break
      else
        echo "  - Invalid selection."
      fi
    done

    read -p "  - Enter the GitHub repository name (default: ${projectName}): " githubRepo
    if [ -z "$githubRepo" ]; then
      githubRepo="$projectName"
    fi

    echo "  - Creating GitHub repository '$githubOrg/$githubRepo'..."
    gh repo create "$githubOrg/$githubRepo" --private --source=. --remote=origin

    # --- Team Selection ---
    echo "  - Fetching teams for '$githubOrg' நான"
    mapfile -t teams < <(gh api "orgs/$githubOrg/teams" --jq '.[].slug' 2>/dev/null || true)

    if [ ${#teams[@]} -eq 0 ]; then
      echo "  - No teams found in '$githubOrg' or you don't have permissions to list them."
    else
      echo "  - Select teams to add to the repository (e.g., '1 2 4'). Press Enter when done."
      for i in "${!teams[@]}"; do
        echo "    $((i+1))) ${teams[$i]}"
      done

      read -p "  - Enter team numbers (space-separated): " selected_indices
      if [ -n "$selected_indices" ]; then
        for index in $selected_indices;
          do
          # Validate that the index is a number
          if [[ "$index" =~ ^[0-9]+$ ]] && [ "$index" -ge 1 ] && [ "$index" -le "${#teams[@]}" ]; then
            selected_team_slug=${teams[$((index-1))]}
            read -p "    - Enter role for team '$selected_team_slug' (pull, push, admin, triage, maintain): " teamRole
            if [ -n "$teamRole" ]; then
                echo "  - Granting '$teamRole' access to team '$selected_team_slug' நான"
                gh team add-repo "$selected_team_slug" --repo "$githubOrg/$githubRepo" --role "$teamRole"
            else
                echo "  - No role entered for team '$selected_team_slug'. Skipping."
            fi
          else
            echo "  - Invalid team selection: $index. Skipping."
          fi
        done
      fi
    fi

    # --- Branch Creation ---
    read -p "  - Enter additional branches to create (space-separated, e.g., staging develop): " branches_to_create
    if [ -n "$branches_to_create" ]; then
        git add .
        git commit -m "Initial commit: Bootstrap project with setup script"
        git push -u origin main

        for branch in $branches_to_create;
          do
            echo "  - Creating and pushing branch '$branch'..."
            git checkout -b "$branch"
            git push -u origin "$branch"
        done
        # Go back to the main branch at the end
        git checkout main
    else
        # If no extra branches, just do the initial commit and push
        git add .
        git commit -m "Initial commit: Bootstrap project with setup script"
        git push -u origin main
    fi

    echo "  - Successfully pushed to GitHub."
  fi
fi

# --- Final Message ---
echo ""
echo "✅ Project '$projectName' backend bootstrapped successfully!"
echo "   Location: $PWD"
echo ""
echo ">>> Next Steps:"
echo "   1. Review and edit the ".env" file."
echo "   2. Run \"npm install\"."

echo "   3. Start the development server: \"npm run dev\"."

echo ""
echo "Happy Coding! 🎉"

exit 0ed to GitHub."
  fi
fi

# --- Final Message ---
echo ""
echo "✅ Project '$projectName' backend bootstrapped successfully!"
echo "   Location: $PWD"
echo ""
echo ">>> Next Steps:"
echo "   1. Review and edit the ".env" file."
echo "   2. Run \"npm install\"."

echo "   3. Start the development server: \"npm run dev\"."

echo ""
echo "Happy Coding! 🎉"

exit 0