x_HAULER_L_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr HAULER_L_path
	jmp far_leave
x_HAULER_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr HAULER_path
	jmp far_leave
x_KESTREL_L_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr KESTREL_L_path
	jmp far_leave
x_KESTREL_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr KESTREL_path
	jmp far_leave
x_LANCER_L_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr LANCER_L_path
	jmp far_leave
x_LANCER_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr LANCER_path
	jmp far_leave
x_POD_L_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr POD_L_path
	jmp far_leave
x_POD_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr POD_path
	jmp far_leave
x_ROCK_L_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr ROCK_L_path
	jmp far_leave
x_ROCK_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr ROCK_path
	jmp far_leave
x_SHADE_L_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr SHADE_L_path
	jmp far_leave
x_SHADE_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr SHADE_path
	jmp far_leave
x_SKULLPTS_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr SKULLPTS_path
	jmp far_leave
x_STATION_path	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr STATION_path
	jmp far_leave
x_arrange	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr arrange
	jmp far_leave
x_bigXY	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr bigXY
	jmp far_leave
x_buildLut3	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_sky
	sta cur_port
	sta PORTB
	lda far_a
	jsr buildLut3
	jmp far_leave
x_buildLut6	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_sky
	sta cur_port
	sta PORTB
	lda far_a
	jsr buildLut6
	jmp far_leave
x_cargoSum	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr cargoSum
	jmp far_leave
x_clearSpace	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr clearSpace
	jmp far_leave
x_copyStr	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game2
	sta cur_port
	sta PORTB
	lda far_a
	jsr copyStr
	jmp far_leave
x_corridor	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_art
	sta cur_port
	sta PORTB
	lda far_a
	jsr corridor
	jmp far_leave
x_describe	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr describe
	jmp far_leave
x_drawBalls	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_balls
	sta cur_port
	sta PORTB
	lda far_a
	jsr drawBalls
	jmp far_leave
x_drawCockpit	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_hud
	sta cur_port
	sta PORTB
	lda far_a
	jsr drawCockpit
	jmp far_leave
x_drawDots	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_ship
	sta cur_port
	sta PORTB
	lda far_a
	jsr drawDots
	jmp far_leave
x_drawEdges	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_ship
	sta cur_port
	sta PORTB
	lda far_a
	jsr drawEdges
	jmp far_leave
x_drawLogo	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_hud
	sta cur_port
	sta PORTB
	lda far_a
	jsr drawLogo
	jmp far_leave
x_drawShip	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_ship
	sta cur_port
	sta PORTB
	lda far_a
	jsr drawShip
	jmp far_leave
x_drawShot	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_ship
	sta cur_port
	sta PORTB
	lda far_a
	jsr drawShot
	jmp far_leave
x_endStr	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game2
	sta cur_port
	sta PORTB
	lda far_a
	jsr endStr
	jmp far_leave
x_faces	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_ship
	sta cur_port
	sta PORTB
	lda far_a
	jsr faces
	jmp far_leave
x_flyObj	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr flyObj
	jmp far_leave
x_game	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game2
	sta cur_port
	sta PORTB
	lda far_a
	jsr game
	jmp far_leave
x_gauge	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_hud
	sta cur_port
	sta PORTB
	lda far_a
	jsr gauge
	jmp far_leave
x_goodPtr	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr goodPtr
	jmp far_leave
x_instruments	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game2
	sta cur_port
	sta PORTB
	lda far_a
	jsr instruments
	jmp far_leave
x_keepSky	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr keepSky
	jmp far_leave
x_loadPlanet	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr loadPlanet
	jmp far_leave
x_loadSystem	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr loadSystem
	jmp far_leave
x_minmax	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_ship
	sta cur_port
	sta PORTB
	lda far_a
	jsr minmax
	jmp far_leave
x_modelName	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game2
	sta cur_port
	sta PORTB
	lda far_a
	jsr modelName
	jmp far_leave
x_moveStars	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr moveStars
	jmp far_leave
x_msgTick	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_hud
	sta cur_port
	sta PORTB
	lda far_a
	jsr msgTick
	jmp far_leave
x_mulS	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr mulS
	jmp far_leave
x_newThing	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr newThing
	jmp far_leave
x_objPtr	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr objPtr
	jmp far_leave
x_panelPlain	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_hud
	sta cur_port
	sta PORTB
	lda far_a
	jsr panelPlain
	jmp far_leave
x_perspective	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_ship
	sta cur_port
	sta PORTB
	lda far_a
	jsr perspective
	jmp far_leave
x_planetColors	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_hud
	sta cur_port
	sta PORTB
	lda far_a
	jsr planetColors
	jmp far_leave
x_planetShapes	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_hud
	sta cur_port
	sta PORTB
	lda far_a
	jsr planetShapes
	jmp far_leave
x_planetSize	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr planetSize
	jmp far_leave
x_pokeyOut	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_sound
	sta cur_port
	sta PORTB
	lda far_a
	jsr pokeyOut
	jmp far_leave
x_prepBoom	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr prepBoom
	jmp far_leave
x_prepSun	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr prepSun
	jmp far_leave
x_print	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_hud
	sta cur_port
	sta PORTB
	lda far_a
	jsr print
	jmp far_leave
x_project	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr project
	jmp far_leave
x_putNum	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game2
	sta cur_port
	sta PORTB
	lda far_a
	jsr putNum
	jmp far_leave
x_radar	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_hud
	sta cur_port
	sta PORTB
	lda far_a
	jsr radar
	jmp far_leave
x_rotVec	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr rotVec
	jmp far_leave
x_say	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr say
	jmp far_leave
x_scaleX	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_ship
	sta cur_port
	sta PORTB
	lda far_a
	jsr scaleX
	jmp far_leave
x_scaleY	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_ship
	sta cur_port
	sta PORTB
	lda far_a
	jsr scaleY
	jmp far_leave
x_scaleZ	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_ship
	sta cur_port
	sta PORTB
	lda far_a
	jsr scaleZ
	jmp far_leave
x_setTurn	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr setTurn
	jmp far_leave
x_sfx	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr sfx
	jmp far_leave
x_shipOut	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_ship
	sta cur_port
	sta PORTB
	lda far_a
	jsr shipOut
	jmp far_leave
x_song	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr song
	jmp far_leave
x_sortObjs	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr sortObjs
	jmp far_leave
x_stFlight	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr stFlight
	jmp far_leave
x_steerTicks	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr steerTicks
	jmp far_leave
x_stickCurve	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr stickCurve
	jmp far_leave
x_sunlit	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_balls
	sta cur_port
	sta PORTB
	lda far_a
	jsr sunlit
	jmp far_leave
x_sysPtr	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_game1
	sta cur_port
	sta PORTB
	lda far_a
	jsr sysPtr
	jmp far_leave
x_turnObj	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr turnObj
	jmp far_leave
x_whirl	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_art
	sta cur_port
	sta PORTB
	lda far_a
	jsr whirl
	jmp far_leave
x_winding	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_ship
	sta cur_port
	sta PORTB
	lda far_a
	jsr winding
	jmp far_leave
x_worldLogic	sta far_a
	lda cur_port
	pha
	lda bank_table+bank_logic
	sta cur_port
	sta PORTB
	lda far_a
	jsr worldLogic
	jmp far_leave
call_drawShip__path	jmp (drawShip__path__imm)
	ert <drawShip__path__imm=$FF
call_drawShip__path2	jmp (drawShip__path2__imm)
	ert <drawShip__path2__imm=$FF
call_drawShip__path3	jmp (drawShip__path3__imm)
	ert <drawShip__path3__imm=$FF
