#!/bin/bash

name="Nishita"
number=10
today=$(date)

echo "Enter first number:"
read a

echo "Enter second number:"
read b

sum=$((a+b))
difference=$((a-b))
product=$((a*b))
quotient=$((a/b))
modulus=$((a%b))

echo
echo "===== RESULT ====="
echo "Name: $name"
echo "Number: $number"
echo "Date: $today"
echo "First Number: $a"
echo "Second Number: $b"
echo "Sum: $sum"
echo "Difference: $difference"
echo "Product: $product"
echo "Quotient: $quotient"
echo "Modulus: $modulus"
