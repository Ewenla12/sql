package handlers

import (
	"log"
	"strconv"

	"sql/repository"

	"github.com/gofiber/fiber/v3"
)

// GetCoursesHandler handles GET /courses
func GetCoursesHandler(c fiber.Ctx) error {
	filter := repository.CourseFilter{}

	if v := c.Query("department_id"); v != "" {
		id, err := strconv.Atoi(v)
		if err != nil || id <= 0 {
			return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": "invalid department_id"})
		}
		filter.DepartmentID = id
	}
	if v := c.Query("level"); v != "" {
		level, err := strconv.Atoi(v)
		if err != nil || level <= 0 {
			return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": "invalid level"})
		}
		filter.Level = level
	}

	courses, err := repository.GetCourses(c.Context(), filter)
	if err != nil {
		log.Printf("get courses: %v", err)
		return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{"error": "could not fetch courses"})
	}
	return c.JSON(fiber.Map{"data": courses})
}
