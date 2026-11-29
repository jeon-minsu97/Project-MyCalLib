TARGET = mycalStatic1
TARGET2 = mycalStatic2
OBJS = main.o
LIB_DIR = lib
LIB_TARGET = $(LIB_DIR)/libmycal.a
LIB_OBJS = $(LIB_DIR)/plus.o $(LIB_DIR)/minus.o
CC = aarch64-linux-gnu-gcc
AR = aarch64-linux-gnu-ar
CFLAGS = -c

.PHONY: all lib app clean

all: lib app
	@echo "build finished!"

lib: $(LIB_TARGET)

$(LIB_TARGET): $(LIB_OBJS)
	$(AR) crv $@ $^

app: $(OBJS)
	$(CC) -o $(TARGET2) $(OBJS) -L$(LIB_DIR) -lmycal

%.o: %.c
	$(CC) $(CFLAGS) -o $@ $<

clean:
	@rm -f $(TARGET) $(TARGET2) $(OBJS) $(LIB_TARGET) $(LIB_OBJS)
	@echo "clean finished!"
