package erratum

import (
	"errors"
	"fmt"
)

func Use(opener ResourceOpener, input string) (err error) {
	var resource Resource

	for {
		resource, err = opener()
		if _, ok := errors.AsType[TransientError](err); !ok {
			break
		}
	}

	if err != nil {
		return err
	}

	defer func() {
		err = errors.Join(err, resource.Close())
	}()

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
