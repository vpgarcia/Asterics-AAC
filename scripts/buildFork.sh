set -e

# ------------------------------------------------------------------
# Build for the fork published on GitHub Pages (branch fork-release)
# ------------------------------------------------------------------
# Same as the relevant part of scripts/release.sh, without tags or pushes:
# 1) sets environment PROD (online login + service worker) and a version
# 2) builds app/build and serviceWorkerCachePaths.js
# 3) restores constants.js and aboutView.vue, keeps serviceWorker.js versioned
#    (a changed service worker makes installed apps update)
# Dependencies must be installed with: npx yarn@1.22.22 install --frozen-lockfile
# Afterwards: git add -A app/build serviceWorker.js serviceWorkerCachePaths.js && git commit

SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$SCRIPT_DIR"

version="fork-$(date +%Y-%m-%d-%H.%M)"
echo "building version $version ..."

# replace version of a previous fork build with the placeholder again
sed -i -E "s/fork-[0-9]{4}-[0-9]{2}-[0-9]{2}-[0-9]{2}\.[0-9]{2}/#ASTERICS_GRID_VERSION#/g" serviceWorker.js

sed -i -e "s/#ASTERICS_GRID_VERSION#/$version/g" src/js/util/constants.js
sed -i -e "s/#ASTERICS_GRID_ENV#/PROD/g" src/js/util/constants.js
sed -i -e "s/#ASTERICS_GRID_VERSION#/$version/g" src/vue-components/views/aboutView.vue
sed -i -e "s/#ASTERICS_GRID_VERSION#/$version/g" serviceWorker.js

rm -rf app/build
npm run build || { git checkout src/js/util/constants.js src/vue-components/views/aboutView.vue; exit 1; }

git checkout src/js/util/constants.js src/vue-components/views/aboutView.vue
echo "$version built"
