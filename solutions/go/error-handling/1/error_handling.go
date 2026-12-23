package erratum

import (
	"errors"
	"fmt"
)

func Use(opener ResourceOpener, input string) (err error) {
	var resource Resource
	isTransientErr := true

	for isTransientErr {
		resource, err = opener()
		_, isTransientErr = errors.AsType[TransientError](err)
	}

	if err != nil {
		return err
	}
	defer resource.Close()

	defer func() {
		if r := recover(); r != nil {
			switch val := r.(type) {
			case error:
				err = val
				frobErr, ok := errors.AsType[FrobError](val)
				if ok {
					resource.Defrob(frobErr.defrobTag)
				}
			default:
				err = fmt.Errorf("unhandled panic: %v", val)
			}
		}
	}()

	resource.Frob(input)
	return nil
}
