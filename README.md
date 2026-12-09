1.- Install arm-none-eabi for your system (check you can cross compile sw/apps/main.c)
2.- Install verilator (version 5, sudo apt-get install verilator, verilator --version)
3.- Install gtkwave from source (https://github.com/gtkwave/gtkwave)
4.- test: 
    make compile WAIVERS="../scripts/sim/waivers.vlt" DEFINES="-DVCD"
    gtkwave ./build/waveform.vcd
