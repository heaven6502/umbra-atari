; written by tools/paths6502.py
KESTREL_path
	ldx axN
	lda axN+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+0
	sta axT+0+1
	ldx axR
	lda axR+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+2
	lda rH
	sta axT+2+1
	ldx axU
	lda axU+1
	sta rH
	txa
	asl @
	tax
	rol rH
	stx axT+4
	lda rH
	sta axT+4+1
	ldx axN
	lda axN+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+6
	lda rH
	sta axT+6+1
	ldx axO
	lda axO+1
	sta rH
	ldy #10
	sta (rIXL),y
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #11
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	ldy #1
	sta (rIXL),y
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	ldy #7
	sta (rIXL),y
	txa
	sec
	sbc axR
	tax
	lda rH
	sbc axR+1
	sta rH
	txa
	sec
	sbc axR
	tax
	lda rH
	sbc axR+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #2
	sta (rIXL),y
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	ldy #6
	sta (rIXL),y
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	txa
	clc
	adc axT+6
	tax
	lda rH
	adc axT+6+1
	sta rH
	ldy #5
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	ldy #0
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	ldy #4
	sta (rIXL),y
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	ldy #9
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #8
	sta (rIXL),y
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #3
	sta (rIXL),y
	rts
KESTREL_L_path
	ldx axN
	lda axN+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+0
	sta axT+0+1
	ldx axR
	lda axR+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+2
	sta axT+2+1
	ldx axN
	lda axN+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	stx axT+4
	lda rH
	sta axT+4+1
	ldx axO
	lda axO+1
	sta rH
	ldy #6
	sta (rIXL),y
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #1
	sta (rIXL),y
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	ldy #4
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	sec
	sbc axU
	tax
	lda rH
	sbc axU+1
	sta rH
	txa
	sec
	sbc axU
	tax
	lda rH
	sbc axU+1
	sta rH
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	ldy #5
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	ldy #3
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	ldy #0
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	ldy #2
	sta (rIXL),y
	rts
LANCER_path
	ldx axR
	lda axR+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+0
	sta axT+0+1
	ldx axN
	lda axN+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+2
	sta axT+2+1
	ldx axO
	lda axO+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	ldy #3
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #1
	sta (rIXL),y
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #2
	sta (rIXL),y
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #4
	sta (rIXL),y
	txa
	sec
	sbc axU
	tax
	lda rH
	sbc axU+1
	sta rH
	txa
	sec
	sbc axN
	tax
	lda rH
	sbc axN+1
	sta rH
	ldy #5
	sta (rIXL),y
	txa
	sec
	sbc axU
	tax
	lda rH
	sbc axU+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #0
	sta (rIXL),y
	rts
LANCER_L_path
	ldx axR
	lda axR+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+0
	sta axT+0+1
	ldx axN
	lda axN+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+2
	sta axT+2+1
	ldx axN
	lda axN+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+4
	sta axT+4+1
	ldx axO
	lda axO+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	ldy #3
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #1
	sta (rIXL),y
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #2
	sta (rIXL),y
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	ldy #0
	sta (rIXL),y
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	ldy #4
	sta (rIXL),y
	rts
HAULER_path
	ldx axN
	lda axN+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+0
	sta axT+0+1
	ldx axU
	lda axU+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+2
	sta axT+2+1
	ldx axR
	lda axR+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+4
	sta axT+4+1
	ldx axR
	lda axR+1
	sta rH
	txa
	asl @
	tax
	rol rH
	stx axT+6
	lda rH
	sta axT+6+1
	ldx axO
	lda axO+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #8
	sta (rIXL),y
	txa
	sec
	sbc axR
	tax
	lda rH
	sbc axR+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #6
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	ldy #4
	sta (rIXL),y
	txa
	sec
	sbc axR
	tax
	lda rH
	sbc axR+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #3
	sta (rIXL),y
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	txa
	sec
	sbc axN
	tax
	lda rH
	sbc axN+1
	sta rH
	txa
	sec
	sbc axN
	tax
	lda rH
	sbc axN+1
	sta rH
	ldy #9
	sta (rIXL),y
	txa
	sec
	sbc axN
	tax
	lda rH
	sbc axN+1
	sta rH
	txa
	sec
	sbc axN
	tax
	lda rH
	sbc axN+1
	sta rH
	ldy #12
	sta (rIXL),y
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	ldy #11
	sta (rIXL),y
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	ldy #10
	sta (rIXL),y
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #5
	sta (rIXL),y
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	ldy #7
	sta (rIXL),y
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #0
	sta (rIXL),y
	txa
	clc
	adc axT+6
	tax
	lda rH
	adc axT+6+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #1
	sta (rIXL),y
	txa
	sec
	sbc axT+6
	tax
	lda rH
	sbc axT+6+1
	sta rH
	txa
	sec
	sbc axT+6
	tax
	lda rH
	sbc axT+6+1
	sta rH
	ldy #2
	sta (rIXL),y
	rts
HAULER_L_path
	ldx axN
	lda axN+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+0
	lda rH
	sta axT+0+1
	ldx axR
	lda axR+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+2
	sta axT+2+1
	ldx axR
	lda axR+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+4
	sta axT+4+1
	ldx axO
	lda axO+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #0
	sta (rIXL),y
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	sec
	sbc axU
	tax
	lda rH
	sbc axU+1
	sta rH
	ldy #5
	sta (rIXL),y
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #4
	sta (rIXL),y
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	ldy #1
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	ldy #2
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	ldy #3
	sta (rIXL),y
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	sec
	sbc axN
	tax
	lda rH
	sbc axN+1
	sta rH
	txa
	sec
	sbc axN
	tax
	lda rH
	sbc axN+1
	sta rH
	ldy #6
	sta (rIXL),y
	rts
SHADE_path
	ldx axR
	lda axR+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+0
	lda rH
	sta axT+0+1
	ldx axN
	lda axN+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	stx axT+2
	lda rH
	sta axT+2+1
	ldx axN
	lda axN+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+4
	lda rH
	sta axT+4+1
	ldx axO
	lda axO+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #4
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #12
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #0
	sta (rIXL),y
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	ldy #2
	sta (rIXL),y
	txa
	sec
	sbc axR
	tax
	lda rH
	sbc axR+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	ldy #7
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	sec
	sbc axU
	tax
	lda rH
	sbc axU+1
	sta rH
	ldy #1
	sta (rIXL),y
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	ldy #10
	sta (rIXL),y
	txa
	sec
	sbc axU
	tax
	lda rH
	sbc axU+1
	sta rH
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	ldy #5
	sta (rIXL),y
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	ldy #3
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #9
	sta (rIXL),y
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #11
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #6
	sta (rIXL),y
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	ldy #8
	sta (rIXL),y
	rts
SHADE_L_path
	ldx axR
	lda axR+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+0
	sta axT+0+1
	ldx axN
	lda axN+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	stx axT+2
	lda rH
	sta axT+2+1
	ldx axO
	lda axO+1
	sta rH
	ldy #6
	sta (rIXL),y
	txa
	sec
	sbc axR
	tax
	lda rH
	sbc axR+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #4
	sta (rIXL),y
	txa
	sec
	sbc axR
	tax
	lda rH
	sbc axR+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #1
	sta (rIXL),y
	txa
	sec
	sbc axR
	tax
	lda rH
	sbc axR+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #0
	sta (rIXL),y
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	ldy #2
	sta (rIXL),y
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #3
	sta (rIXL),y
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #5
	sta (rIXL),y
	rts
ROCK_path
	ldx axU
	lda axU+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+0
	lda rH
	sta axT+0+1
	ldx axN
	lda axN+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+2
	lda rH
	sta axT+2+1
	ldx axR
	lda axR+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+4
	lda rH
	sta axT+4+1
	ldx axO
	lda axO+1
	sta rH
	txa
	sec
	sbc axR
	tax
	lda rH
	sbc axR+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #3
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #4
	sta (rIXL),y
	txa
	sec
	sbc axR
	tax
	lda rH
	sbc axR+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	sec
	sbc axU
	tax
	lda rH
	sbc axU+1
	sta rH
	ldy #5
	sta (rIXL),y
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #2
	sta (rIXL),y
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #0
	sta (rIXL),y
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	ldy #1
	sta (rIXL),y
	rts
ROCK_L_path
	ldx axU
	lda axU+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+0
	lda rH
	sta axT+0+1
	ldx axN
	lda axN+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+2
	lda rH
	sta axT+2+1
	ldx axR
	lda axR+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+4
	lda rH
	sta axT+4+1
	ldx axO
	lda axO+1
	sta rH
	txa
	sec
	sbc axR
	tax
	lda rH
	sbc axR+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #3
	sta (rIXL),y
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axR
	tax
	lda rH
	adc axR+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #4
	sta (rIXL),y
	txa
	sec
	sbc axR
	tax
	lda rH
	sbc axR+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	sec
	sbc axU
	tax
	lda rH
	sbc axU+1
	sta rH
	ldy #5
	sta (rIXL),y
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #2
	sta (rIXL),y
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #0
	sta (rIXL),y
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	ldy #1
	sta (rIXL),y
	rts
POD_path
	ldx axN
	lda axN+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+0
	sta axT+0+1
	ldx axR
	lda axR+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+2
	lda rH
	sta axT+2+1
	ldx axN
	lda axN+1
	sta rH
	txa
	asl @
	tax
	rol rH
	stx axT+4
	lda rH
	sta axT+4+1
	ldx axO
	lda axO+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #4
	sta (rIXL),y
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #5
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #6
	sta (rIXL),y
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	ldy #1
	sta (rIXL),y
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	ldy #3
	sta (rIXL),y
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	ldy #2
	sta (rIXL),y
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #0
	sta (rIXL),y
	rts
POD_L_path
	ldx axR
	lda axR+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+0
	lda rH
	sta axT+0+1
	ldx axO
	lda axO+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #1
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #2
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #0
	sta (rIXL),y
	rts
STATION_path
	ldx axR
	lda axR+1
	sta rH
	txa
	asl @
	tax
	rol rH
	stx axT+0
	lda rH
	sta axT+0+1
	ldx axU
	lda axU+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+2
	sta axT+2+1
	ldx axR
	lda axR+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+4
	sta axT+4+1
	ldx axU
	lda axU+1
	sta rH
	txa
	asl @
	tax
	rol rH
	stx axT+6
	lda rH
	sta axT+6+1
	ldx axR
	lda axR+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+8
	sta axT+8+1
	ldx axU
	lda axU+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+10
	sta axT+10+1
	ldx axO
	lda axO+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #8
	sta (rIXL),y
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #16
	sta (rIXL),y
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #15
	sta (rIXL),y
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	ldy #23
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #21
	sta (rIXL),y
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	ldy #11
	sta (rIXL),y
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #12
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #18
	sta (rIXL),y
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #24
	sta (rIXL),y
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	txa
	clc
	adc axT+6
	tax
	lda rH
	adc axT+6+1
	sta rH
	ldy #14
	sta (rIXL),y
	txa
	sec
	sbc axT+6
	tax
	lda rH
	sbc axT+6+1
	sta rH
	txa
	sec
	sbc axT+6
	tax
	lda rH
	sbc axT+6+1
	sta rH
	ldy #13
	sta (rIXL),y
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	ldy #19
	sta (rIXL),y
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	ldy #10
	sta (rIXL),y
	txa
	clc
	adc axT+6
	tax
	lda rH
	adc axT+6+1
	sta rH
	ldy #20
	sta (rIXL),y
	txa
	clc
	adc axT+6
	tax
	lda rH
	adc axT+6+1
	sta rH
	ldy #9
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	ldy #2
	sta (rIXL),y
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #1
	sta (rIXL),y
	txa
	sec
	sbc axT+8
	tax
	lda rH
	sbc axT+8+1
	sta rH
	txa
	sec
	sbc axT+8
	tax
	lda rH
	sbc axT+8+1
	sta rH
	ldy #6
	sta (rIXL),y
	txa
	clc
	adc axT+8
	tax
	lda rH
	adc axT+8+1
	sta rH
	txa
	sec
	sbc axU
	tax
	lda rH
	sbc axU+1
	sta rH
	ldy #17
	sta (rIXL),y
	txa
	sec
	sbc axT+8
	tax
	lda rH
	sbc axT+8+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	ldy #5
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	ldy #22
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	sec
	sbc axT+10
	tax
	lda rH
	sbc axT+10+1
	sta rH
	ldy #4
	sta (rIXL),y
	txa
	clc
	adc axT+10
	tax
	lda rH
	adc axT+10+1
	sta rH
	txa
	clc
	adc axT+10
	tax
	lda rH
	adc axT+10+1
	sta rH
	ldy #7
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #0
	sta (rIXL),y
	txa
	sec
	sbc axT+10
	tax
	lda rH
	sbc axT+10+1
	sta rH
	txa
	sec
	sbc axT+10
	tax
	lda rH
	sbc axT+10+1
	sta rH
	ldy #3
	sta (rIXL),y
	rts
SKULLPTS_path
	ldx axU
	lda axU+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+0
	sta axT+0+1
	ldx axO
	lda axO+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #0
	sta (rIXL),y
	lda skullBack
	beq *+3
	rts
	stx axO
	lda rH
	sta axO+1
	ldx axU
	lda axU+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	stx axT+0
	sta axT+0+1
	ldx axN
	lda axN+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+2
	lda rH
	sta axT+2+1
	ldx axR
	lda axR+1
	sta rH
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	stx axT+4
	lda rH
	sta axT+4+1
	ldx axO
	lda axO+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	txa
	clc
	adc axT+2
	tax
	lda rH
	adc axT+2+1
	sta rH
	ldy #3
	sta (rIXL),y
	txa
	sec
	sbc axT+4
	tax
	lda rH
	sbc axT+4+1
	sta rH
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #2
	sta (rIXL),y
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	txa
	clc
	adc axT+4
	tax
	lda rH
	adc axT+4+1
	sta rH
	ldy #1
	sta (rIXL),y
	lda ballNo
	cmp #TEETH
	bcs *+3
	rts
	stx axO
	lda rH
	sta axO+1
	ldx axR
	lda axR+1
	sta rH
	txa
	asl @
	tax
	rol rH
	stx axT+0
	lda rH
	sta axT+0+1
	ldx axU
	lda axU+1
	sta rH
	sta rD
	stx rE
	txa
	asl @
	tax
	rol rH
	txa
	asl @
	tax
	rol rH
	txa
	clc
	adc rE
	tax
	lda rH
	adc rD
	sta rH
	txa
	asl @
	tax
	rol rH
	stx axT+2
	lda rH
	sta axT+2+1
	ldx axO
	lda axO+1
	sta rH
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	txa
	sec
	sbc axT+2
	tax
	lda rH
	sbc axT+2+1
	sta rH
	txa
	sec
	sbc axN
	tax
	lda rH
	sbc axN+1
	sta rH
	ldy #5
	sta (rIXL),y
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #7
	sta (rIXL),y
	txa
	sec
	sbc axT+0
	tax
	lda rH
	sbc axT+0+1
	sta rH
	ldy #9
	sta (rIXL),y
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axU
	tax
	lda rH
	adc axU+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	txa
	clc
	adc axN
	tax
	lda rH
	adc axN+1
	sta rH
	ldy #8
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #6
	sta (rIXL),y
	txa
	clc
	adc axT+0
	tax
	lda rH
	adc axT+0+1
	sta rH
	ldy #4
	sta (rIXL),y
	rts
