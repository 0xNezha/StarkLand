#!/bin/bash

pkill -f "katana --disable-fee"
pkill -f "torii -d indexer.db"
pkill -f "tee katana_output.txt"
pkill -f "tee sozo_output.txt"
pkill -f "tee touch_output.txt"
# Asynchronously execute katana command, redirecting output to both katana_output.txt and terminal
katana --disable-fee 2>&1 | tee katana_output.txt &

# Wait for "JSON-RPC server started" to appear in katana output file, then comment line 22 of Scarb.toml
while ! grep -q "JSON-RPC server started" katana_output.txt
do
    sleep 1
done

echo "Adding # comment to Scarb.toml..."

# Comment line 22 of Scarb.toml file
awk '{ if ($0 ~ /world_address/) { sub(/world_address/, "#world_address"); print; next } } 1' Scarb.toml > output_file && rm Scarb.toml
mv output_file Scarb.toml

# Asynchronously execute sozo command, outputting results to both sozo_output.txt and terminal
sozo build 2>&1 | tee sozo_output.txt &

# Wait for "Finished" to appear in sozo_output.txt
while ! grep -q "Finished" sozo_output.txt; do
    sleep 1
done

# When "Finished" appears, execute sozo migrate --name test command
sozo migrate --name test 2>&1 | tee -a sozo_output.txt

# Wait for "Successfully migrated World on block" to appear in sozo output file, then uncomment line 22 of Scarb.toml
while ! grep -q "Successfully" sozo_output.txt
do
    sleep 1
    echo "Waiting for sozo to complete..."
done

echo "Restoring Scarb.toml comment..."

# Uncomment line 22 of Scarb.toml file
awk '{ gsub(/#world_address/, "world_address"); print }' Scarb.toml > output_file && rm Scarb.toml
mv output_file Scarb.toml

echo "Preparing to create indexer db"

# Check if indexer.db file exists in current directory, if not, execute touch
if [ ! -f "indexer.db" ]; then
    touch indexer.db
    echo "indexer.db created successfully"
fi

# Asynchronously execute touch command, outputting results to both touch_output.txt and terminal
echo "Preparing to start Torii ..."

nohup torii -d indexer.db > torii_output.txt 2>&1 &

echo "Torii started successfully"

echo "Executing permission setup script"

./scripts/default_auth.sh
