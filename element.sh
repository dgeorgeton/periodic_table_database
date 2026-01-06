#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"
INPUT=$1

GETDATA() {
  if [[ -z $ELDATA ]]
  then
    echo I could not find that element in the database.
  else # FINISH
    echo $ELDATA | while IFS="|" read -r NUMBER SYMBOL ELEMENT
    do
      PRODATA=$($PSQL "SELECT * FROM properties WHERE atomic_number = $NUMBER")
      echo $PRODATA | while IFS="|" read -r NUMBER MASS MELTING BOILING TYPEID
        do 
          TYPEDATA=$($PSQL "SELECT type FROM types WHERE type_id = $TYPEID")
          echo -e "The element with atomic number $NUMBER is $ELEMENT ($SYMBOL). It's a $TYPEDATA, with a mass of $MASS amu. $ELEMENT has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
        done
    done
  fi
}

if [[ ! -z $INPUT ]]
then
    # check if input is a number
  if [[ ! $INPUT =~ ^[0-9]+$ ]]
  then
    # if not a number, check if it's a longer string
    if [[ $(expr length "$INPUT") > 2 ]]
    then  
      ELDATA=$($PSQL "SELECT * FROM elements WHERE name = '$INPUT'")
      GETDATA
    else
      ELDATA=$($PSQL "SELECT * FROM elements WHERE symbol = '$INPUT'")
      GETDATA
    fi
  else
    ELDATA=$($PSQL "SELECT * FROM elements WHERE atomic_number = '$INPUT'")
    GETDATA  
  fi
else 
  echo Please provide an element as an argument.
fi

