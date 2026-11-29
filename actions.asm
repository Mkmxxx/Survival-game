//inventory indices
.equ    cooked_meat, 0
.equ    raw_meat, 1
.equ    berries, 2
.equ    wood, 3
.equ    water, 4


// reduce hunger and thirst when performing action
.global reduceStats
reduceStats:
    stp x19, x20, [sp, -16]!
    stp x21, x30, [sp, -16]!

    mov w19, w0     // save food cost
    mov w20, w1     // save water cost

    // decrease food
    bl getFood
    sub w0, w0, w19
    cmp w0, 0
    b.ge reduce_food_checked
    mov w0, 0   //prevent negative food

reduce_food_checked:
    bl setFood

    // decrease water
    bl getWater
    sub w0, w0, w20
    cmp w0, 0
    b.ge reduce_water_checked
    mov w0, 0   //prevent negative water

reduce_water_checked:
    bl setWater

    //print updated food
    bl getFood
    mov w1, w0
    ldr x0, =foodString
    bl printf

    //print updated water
    bl getWater
    mov w1, w0
    ldr x0, =waterString
    bl printf

    mov w0, 0
    ldp x21, x30, [sp], 16
    ldp x19, x20, [sp], 16
    ret

// action for hunting
.global hunt
hunt:
    stp x19, x30, [sp, -16]!

    bl getEnergy
    mov w19, w0

    // if less than 15, performs actions at a cost
    cmp w19, 15
    b.lt hunt_low_energy

    // performs action if player has at least 15 energy
    sub w0, w19, 15
    bl setEnergy

    // decrease food and water
    mov w0, 5
    mov w1, 5
    bl reduceStats

    // gain 3 meat
    mov w0, raw_meat
    mov w1, 3
    bl add_inventory

    mov w0, 0
    b hunt_end

hunt_low_energy:
    // depletes energy
    mov w0, 0
    bl setEnergy

    // lose 10 health
    bl getHealth
    sub w0, w0, 10
    cmp w0, 0
    b.ge hunt_health_checked
    mov w0, 0
    // error here, if health is 0 should likely end the game

// gain 1 meat if remaining health is greater than 0
hunt_health_checked:
    bl setHealth

    //print updated health
    bl getHealth
    mov w1, w0
    ldr x0, =healthString
    bl printf

    //print updated energy
    bl getEnergy
    mov w1, w0
    ldr x0, =energyString
    bl printf

    bl getHealth
    cmp w0, 0
    b.eq hunt_dead

    // gain 1 meat
    mov w0, raw_meat
    mov w1, 1
    bl add_inventory
    mov w0, 0
    b hunt_end

hunt_dead
    mov w0, -1
    b hunt_end

hunt_end:
    ldp x19, x30, [sp], 16
    ret

// action for collecting water
.global gatherWater
gatherWater:
    stp x19, x30, [sp, -16]!

    bl getEnergy
    mov w19, w0

    cmp w19, 10
    b.lt gatherWater_low_energy

    sub w0, w19, 10
    bl setEnergy

    //add 2 water to inventory
    mov w0, water
    mov w1, 2
    bl add_inventory

    //decrease food
    mov w0, 3
    mov w1, 0
    bl reduceStats

    //print updated energy
    bl getEnergy
    mov w1, w0
    ldr x0, =energyString
    bl printf

    // add 25 water
    bl getWater
    add w0, w0, 25
    cmp w0, 100
    b.le gatherWater_limit_checked
    mov w0, 100
    b gatherWater_limit_checked

gatherWater_limit_checked:
    bl setWater

    //print final water
    bl getWater
    mov w1, w0
    ldr x0, =waterString
    bl printf

    mov w0, 0
    b gatherWater_end

gatherWater_low_energy:
    mov w0, -1
    b gatherWater_end
    \\ error here, this does nothing

gatherWater_end:
    ldp x19, x30, [sp], 16
    ret

// action for eating food
.global eat
eat:
    stp x19, x30, [sp, -16]!

    // eat 1 cooked meat
    mov w0, cooked_meat
    mov w1, 1
    bl take_inventory
    cmp w0, 0
    b.eq eat_has_food

    // if no meat in inventory, eat 1 berry
    mov w0, berries
    mov w1, 1
    bl take_inventory
    cmp w0, 0
    b.lt eat_no_food

eat_has_food:
    bl getHealth
    add w0, w0, 15
    cmp w0, 100
    b.le eat_health_checked
    mov w0, 100
    b eat_health_checked

eat_health_checked:
    bl setHealth

    mov w0, 0
    b eat_end

eat_no_food:
    mov w0, -1
    b eat_end
    // error, does nothing

eat_end:
    ldp x19, x30, [sp], 16
    ret

// action for drinking water
.global drinkWater
drinkWater:
    stp x19, x30, [sp, -16]!

    // take 1 water
    mov w0, water
    mov w1, 1
    bl take_inventory

    cmp w0, 0
    b.lt drink_no_water

    // restore health
    bl getHealth
    add w0, w0, 10

    cmp w0, 100
    b.le drink_health_checked
    mov w0, 100
    b drink_health_checked

drink_health_checked:
    bl setHealth

    mov w0, 0
    b drink_end

drink_no_water:
    mov w0, -1
    b drink_end
    // error, does nothing

drink_end:
    ldp x19, x30, [sp], 16
    ret

// action for exploring, gathers wood and berries
.global explore
explore:
    stp x19, x30, [sp, -16]!

    // check energy
    bl getEnergy
    mov w19, w0

    // does not perform action if not enough energy
    cmp w19, 20
    b.lt explore_low_energy

    // subtract energy
    sub w0, w19, 20
    bl setEnergy

    // collect 3 wood
    mov w0, wood
    mov w1, 3
    bl add_inventory

    // collect 3 berries
    mov w0, berries
    mov w1, 3
    bl add_inventory

    //decrease food and water
    mov w0, 10
    mov w1, 10
    bl reduceStats

    // print updated energy
    bl getEnergy
    mov w1, w0
    ldr x0, =energyString
    bl printf

    mov w0, 0
    b explore_end

explore_low_energy:
    mov w0, -1
    b explore_end
    // error, does nothing

explore_end:
    ldp x19, x30, [sp], 16
    ret

// action for building or upgrading shelter
.global buildShelter
buildShelter:
    stp x19, x30, [sp, -16]!

    bl getEnergy
    mov w19, w0

    cmp w19, 20
    b.lt build_no_resources

    // take 10 wood
    mov w0, wood
    mov w1, 10
    bl take_inventory
    cmp w0, 0
    b.lt build_no_resources

    // subtract energy
    sub w0, w19, 20
    bl setEnergy

    // upgrade shelter
    bl getShelter
    add w0, w0, 20
    cmp w0, 100
    b.le build_shelter_limit_checked
    mov w0, 100
    b build_shelter_limit_checked

build_shelter_limit_checked:
    bl setShelter

    //decrease hunger and thirst
    mov w0, 10
    mov w1, 10
    bl reduceStats

    //print updated energy
    bl getEnergy
    mov w1, w0
    ldr x0, =energyString
    bl printf

    //print updated shelter
    bl getShelter
    mov w1, w0
    ldr x0, =shelterString
    bl printf

    mov w0, 0
    b build_end

build_no_resources:
    mov w0, -1
    b build_end
    // error, does nothing

build_end:
    ldp x19, x30, [sp], 16
    ret

.global sleep
sleep:
    stp x19, x30, [sp, -16]!

    bl getEnergy
    mov w19, w0
    add w19,w19,20
    cmp w19, 100
    b.le sleep_checked
    mov w0, 100
    b sleep_energy

sleep_energy:
    bl setEnergy

    bl getFood
    mov w19,w0
    sub w19,w19,10
    cmp w19,0
    b.le die // not die but decrease health 
    bl setFood

    bl getWater
    mov w19,w0
    sub w19,w19,10
    cmp w19,0
    b.le die // not die but decrease health
    bl setWater
    b sleep_end

sleep_end:
    ldp x19, x30, [sp], 16
    mov w0,0
    ret

.global cook
cook:
    mov w0, raw_meat
    mov w1, 1
    bl take_inventory
    
    cmp w0,0
    b.lt no_raw_meat
    mov w0, cooked_meat
    mov w1,1
    bl add_inventory

    mov w0,0
    ret

no_raw_meat:
    mov w0,-1
    ret
