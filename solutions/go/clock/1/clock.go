package clock

import "fmt"

const minutesPerDay = 60 * 24

// Define the Clock type here.
type Clock struct {
	minutes int
}

func New(h, m int) Clock {
	totalMinutes := (60*h + m) % minutesPerDay
	if totalMinutes < 0 {
		totalMinutes += minutesPerDay
	}
	return Clock{minutes: totalMinutes}
}

func (c Clock) Add(m int) Clock {
	totalMinutes := m + c.minutes
	if totalMinutes < 0 {
		totalMinutes += minutesPerDay
	}
	totalMinutes = totalMinutes % minutesPerDay
	return Clock{minutes: totalMinutes}
}

func (c Clock) Subtract(m int) Clock {
	totalMinutes := c.minutes - (m % minutesPerDay)
	if totalMinutes < 0 {
		totalMinutes += minutesPerDay
	}

	return Clock{minutes: totalMinutes}
}

func (c Clock) String() string {
	hours := c.minutes / 60
	minutes := c.minutes % 60
	return fmt.Sprintf("%02d:%02d", hours, minutes)
}
