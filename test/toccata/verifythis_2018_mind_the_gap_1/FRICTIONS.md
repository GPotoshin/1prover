# verifythis_2018_mind_the_gap_1

[verifythis_2018_mind_the_gap_1](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2018_mind_the_gap_1.en.html). A gap buffer: moving the cursor, inserting, deleting, and a buffer that grows.

## How it is proved

The contract of `growth` leaves room for the larger buffer, and every operation needs a pointer that isn't nil. The contents are compared with the bytes before the operation. The example grows a buffer with something behind the gap.
