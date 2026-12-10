package circularbuffer

import "errors"

// Implement a circular buffer of bytes supporting both overflow-checked writes
// and unconditional, possibly overwriting, writes.
//
// We chose the provided API so that Buffer implements io.ByteReader
// and io.ByteWriter and can be used (size permitting) as a drop in
// replacement for anything using that interface.

type Buffer struct {
	data     []byte
	readPos  int
	writePos int
	count    int
}

var (
	ErrEmpty = errors.New("empty buffer")
	ErrFull  = errors.New("full buffer")
)

func NewBuffer(size int) *Buffer {
	if size < 1 {
		panic("invalid buffer size")
	}
	return &Buffer{data: make([]byte, size)}
}

func (b *Buffer) ReadByte() (byte, error) {
	if b.count == 0 {
		return 0, ErrEmpty
	}
	byteResult := b.data[b.readPos]
	b.readPos = (b.readPos + 1) % len(b.data)
	b.count -= 1
	return byteResult, nil
}

func (b *Buffer) WriteByte(c byte) error {
	if b.count >= len(b.data) {
		return ErrFull
	}
	b.data[b.writePos] = c
	b.writePos = (b.writePos + 1) % len(b.data)
	b.count += 1
	return nil
}

func (b *Buffer) Overwrite(c byte) {
	b.data[b.writePos] = c
	b.writePos = (b.writePos + 1) % len(b.data)
	if b.count < len(b.data) {
		b.count += 1
	} else {
		b.readPos = b.writePos
	}
}

func (b *Buffer) Reset() {
	clear(b.data)
	b.count = 0
	b.readPos = 0
	b.writePos = 0
}
