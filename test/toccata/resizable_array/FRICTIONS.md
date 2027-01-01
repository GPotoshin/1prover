# resizable_array

[resizable_array](https://toccata.gitlabpages.inria.fr/toccata/gallery/resizable_array.en.html). An array that doubles its room, with `dummy` and a length.

## How it is proved

The constructor gives back the header and a dynamic array, and the caller passes both on. In the original the array is a field of the record. A slice in a struct can only be read so far, so this is the one thing that the port does differently.
