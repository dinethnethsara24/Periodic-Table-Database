#!/bin/bash

# Check if argument is provided
if [ $# -eq 0 ]; then
  echo "Please provide an element as an argument."
  exit 0
fi

# Set up PSQL connection
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

input="$1"

# Try to find the element
QUERY="
SELECT 
  e.atomic_number,
  e.name,
  e.symbol,
  p.atomic_mass,
  t.type,
  p.melting_point_celsius,
  p.boiling_point_celsius
FROM elements e
JOIN properties p ON e.atomic_number = p.atomic_number
JOIN types t ON p.type_id = t.type_id
WHERE 
  e.atomic_number::TEXT = '$input' OR 
  e.symbol = '$input' OR 
  e.name = '$input';
"

result=$($PSQL "$QUERY")

if [ -z "$result" ]; then
  echo "I could not find that element in the database."
  exit 0
fi

# Parse the result
IFS='|' read -r atomic_number name symbol atomic_mass type melting_point boiling_point <<< "$result"

# Format atomic_mass to remove trailing zeros
formatted_mass=$(echo "$atomic_mass" | sed 's/\.0*$//;s/\(\.\d*[1-9]\)0*$/\1/')

# Output the result
echo "The element with atomic number $atomic_number is $name ($symbol). It's a $type, with a mass of $formatted_mass amu. $name has a melting point of $melting_point celsius and a boiling point of $boiling_point celsius."