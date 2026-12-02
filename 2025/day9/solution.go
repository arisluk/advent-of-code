package day9

import (
	"bufio"
	"log"
	"os"
	"strconv"
	"strings"
)

func Solve() int {
	file, err := os.Open("2025/day9/input.txt")
	if err != nil {
		log.Fatalf("error opening file: %v", err)
	}

	scanner := bufio.NewScanner(file)

	coords := [][]int{}
	for scanner.Scan() {
		line := scanner.Text()
		parts := strings.Split(line, ",")
		x, _ := strconv.Atoi(parts[0])
		y, _ := strconv.Atoi(parts[1])
		coords = append(coords, []int{x, y})
	}

	res := 0
	for i := range coords {
		for j := i + 1; j < len(coords); j++ {
			res = max(res, area(coords[i], coords[j]))
		}
	}

	return res
}

func area(c1 []int, c2 []int) int {
	return (abs(c1[0]-c2[0]) + 1) * (abs(c1[1]-c2[1]) + 1)
}

func abs(i int) int {
	if i < 0 {
		return -i
	}
	return i
}
