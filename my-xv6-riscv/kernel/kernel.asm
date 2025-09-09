
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0000a117          	auipc	sp,0xa
    80000004:	26813103          	ld	sp,616(sp) # 8000a268 <_GLOBAL_OFFSET_TABLE_+0x8>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	04a000ef          	jal	80000060 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	addi	s0,sp,16
#define MIE_STIE (1L << 5)  // supervisor timer
static inline uint64
r_mie()
{
  uint64 x;
  asm volatile("csrr %0, mie" : "=r" (x) );
    80000022:	304027f3          	csrr	a5,mie
  // enable supervisor-mode timer interrupts.
  w_mie(r_mie() | MIE_STIE);
    80000026:	0207e793          	ori	a5,a5,32
}

static inline void 
w_mie(uint64 x)
{
  asm volatile("csrw mie, %0" : : "r" (x));
    8000002a:	30479073          	csrw	mie,a5
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r" (x) );
    8000002e:	30a027f3          	csrr	a5,0x30a
  
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | (1L << 63)); 
    80000032:	577d                	li	a4,-1
    80000034:	177e                	slli	a4,a4,0x3f
    80000036:	8fd9                	or	a5,a5,a4

static inline void 
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r" (x));
    80000038:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r" (x) );
    8000003c:	306027f3          	csrr	a5,mcounteren
  
  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000040:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    80000044:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r" (x) );
    80000048:	c01027f3          	rdtime	a5
  
  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    8000004c:	000f4737          	lui	a4,0xf4
    80000050:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000054:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80000056:	14d79073          	csrw	stimecmp,a5
}
    8000005a:	6422                	ld	s0,8(sp)
    8000005c:	0141                	addi	sp,sp,16
    8000005e:	8082                	ret

0000000080000060 <start>:
{
    80000060:	1141                	addi	sp,sp,-16
    80000062:	e406                	sd	ra,8(sp)
    80000064:	e022                	sd	s0,0(sp)
    80000066:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000068:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    8000006c:	7779                	lui	a4,0xffffe
    8000006e:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffda827>
    80000072:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000074:	6705                	lui	a4,0x1
    80000076:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000007a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    8000007c:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    80000080:	00001797          	auipc	a5,0x1
    80000084:	dbc78793          	addi	a5,a5,-580 # 80000e3c <main>
    80000088:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    8000008c:	4781                	li	a5,0
    8000008e:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    80000092:	67c1                	lui	a5,0x10
    80000094:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    80000096:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    8000009a:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    8000009e:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    800000a2:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r" (x));
    800000a6:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000aa:	57fd                	li	a5,-1
    800000ac:	83a9                	srli	a5,a5,0xa
    800000ae:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000b2:	47bd                	li	a5,15
    800000b4:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000b8:	f65ff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000bc:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c0:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000c2:	823e                	mv	tp,a5
  asm volatile("mret");
    800000c4:	30200073          	mret
}
    800000c8:	60a2                	ld	ra,8(sp)
    800000ca:	6402                	ld	s0,0(sp)
    800000cc:	0141                	addi	sp,sp,16
    800000ce:	8082                	ret

00000000800000d0 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d0:	7119                	addi	sp,sp,-128
    800000d2:	fc86                	sd	ra,120(sp)
    800000d4:	f8a2                	sd	s0,112(sp)
    800000d6:	f4a6                	sd	s1,104(sp)
    800000d8:	0100                	addi	s0,sp,128
  char buf[32];
  int i = 0;

  while(i < n){
    800000da:	06c05a63          	blez	a2,8000014e <consolewrite+0x7e>
    800000de:	f0ca                	sd	s2,96(sp)
    800000e0:	ecce                	sd	s3,88(sp)
    800000e2:	e8d2                	sd	s4,80(sp)
    800000e4:	e4d6                	sd	s5,72(sp)
    800000e6:	e0da                	sd	s6,64(sp)
    800000e8:	fc5e                	sd	s7,56(sp)
    800000ea:	f862                	sd	s8,48(sp)
    800000ec:	f466                	sd	s9,40(sp)
    800000ee:	8aaa                	mv	s5,a0
    800000f0:	8b2e                	mv	s6,a1
    800000f2:	8a32                	mv	s4,a2
  int i = 0;
    800000f4:	4481                	li	s1,0
    int nn = sizeof(buf);
    if(nn > n - i)
    800000f6:	02000c13          	li	s8,32
    800000fa:	02000c93          	li	s9,32
      nn = n - i;
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    800000fe:	5bfd                	li	s7,-1
    80000100:	a035                	j	8000012c <consolewrite+0x5c>
    if(nn > n - i)
    80000102:	0009099b          	sext.w	s3,s2
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    80000106:	86ce                	mv	a3,s3
    80000108:	01648633          	add	a2,s1,s6
    8000010c:	85d6                	mv	a1,s5
    8000010e:	f8040513          	addi	a0,s0,-128
    80000112:	2ce020ef          	jal	800023e0 <either_copyin>
    80000116:	03750e63          	beq	a0,s7,80000152 <consolewrite+0x82>
      break;
    uartwrite(buf, nn);
    8000011a:	85ce                	mv	a1,s3
    8000011c:	f8040513          	addi	a0,s0,-128
    80000120:	778000ef          	jal	80000898 <uartwrite>
    i += nn;
    80000124:	009904bb          	addw	s1,s2,s1
  while(i < n){
    80000128:	0144da63          	bge	s1,s4,8000013c <consolewrite+0x6c>
    if(nn > n - i)
    8000012c:	409a093b          	subw	s2,s4,s1
    80000130:	0009079b          	sext.w	a5,s2
    80000134:	fcfc57e3          	bge	s8,a5,80000102 <consolewrite+0x32>
    80000138:	8966                	mv	s2,s9
    8000013a:	b7e1                	j	80000102 <consolewrite+0x32>
    8000013c:	7906                	ld	s2,96(sp)
    8000013e:	69e6                	ld	s3,88(sp)
    80000140:	6a46                	ld	s4,80(sp)
    80000142:	6aa6                	ld	s5,72(sp)
    80000144:	6b06                	ld	s6,64(sp)
    80000146:	7be2                	ld	s7,56(sp)
    80000148:	7c42                	ld	s8,48(sp)
    8000014a:	7ca2                	ld	s9,40(sp)
    8000014c:	a819                	j	80000162 <consolewrite+0x92>
  int i = 0;
    8000014e:	4481                	li	s1,0
    80000150:	a809                	j	80000162 <consolewrite+0x92>
    80000152:	7906                	ld	s2,96(sp)
    80000154:	69e6                	ld	s3,88(sp)
    80000156:	6a46                	ld	s4,80(sp)
    80000158:	6aa6                	ld	s5,72(sp)
    8000015a:	6b06                	ld	s6,64(sp)
    8000015c:	7be2                	ld	s7,56(sp)
    8000015e:	7c42                	ld	s8,48(sp)
    80000160:	7ca2                	ld	s9,40(sp)
  }

  return i;
}
    80000162:	8526                	mv	a0,s1
    80000164:	70e6                	ld	ra,120(sp)
    80000166:	7446                	ld	s0,112(sp)
    80000168:	74a6                	ld	s1,104(sp)
    8000016a:	6109                	addi	sp,sp,128
    8000016c:	8082                	ret

000000008000016e <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    8000016e:	711d                	addi	sp,sp,-96
    80000170:	ec86                	sd	ra,88(sp)
    80000172:	e8a2                	sd	s0,80(sp)
    80000174:	e4a6                	sd	s1,72(sp)
    80000176:	e0ca                	sd	s2,64(sp)
    80000178:	fc4e                	sd	s3,56(sp)
    8000017a:	f852                	sd	s4,48(sp)
    8000017c:	f456                	sd	s5,40(sp)
    8000017e:	f05a                	sd	s6,32(sp)
    80000180:	1080                	addi	s0,sp,96
    80000182:	8aaa                	mv	s5,a0
    80000184:	8a2e                	mv	s4,a1
    80000186:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000188:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    8000018c:	00012517          	auipc	a0,0x12
    80000190:	12450513          	addi	a0,a0,292 # 800122b0 <cons>
    80000194:	23b000ef          	jal	80000bce <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    80000198:	00012497          	auipc	s1,0x12
    8000019c:	11848493          	addi	s1,s1,280 # 800122b0 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001a0:	00012917          	auipc	s2,0x12
    800001a4:	1a890913          	addi	s2,s2,424 # 80012348 <cons+0x98>
  while(n > 0){
    800001a8:	0b305d63          	blez	s3,80000262 <consoleread+0xf4>
    while(cons.r == cons.w){
    800001ac:	0984a783          	lw	a5,152(s1)
    800001b0:	09c4a703          	lw	a4,156(s1)
    800001b4:	0af71263          	bne	a4,a5,80000258 <consoleread+0xea>
      if(killed(myproc())){
    800001b8:	716010ef          	jal	800018ce <myproc>
    800001bc:	0b6020ef          	jal	80002272 <killed>
    800001c0:	e12d                	bnez	a0,80000222 <consoleread+0xb4>
      sleep(&cons.r, &cons.lock);
    800001c2:	85a6                	mv	a1,s1
    800001c4:	854a                	mv	a0,s2
    800001c6:	675010ef          	jal	8000203a <sleep>
    while(cons.r == cons.w){
    800001ca:	0984a783          	lw	a5,152(s1)
    800001ce:	09c4a703          	lw	a4,156(s1)
    800001d2:	fef703e3          	beq	a4,a5,800001b8 <consoleread+0x4a>
    800001d6:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001d8:	00012717          	auipc	a4,0x12
    800001dc:	0d870713          	addi	a4,a4,216 # 800122b0 <cons>
    800001e0:	0017869b          	addiw	a3,a5,1
    800001e4:	08d72c23          	sw	a3,152(a4)
    800001e8:	07f7f693          	andi	a3,a5,127
    800001ec:	9736                	add	a4,a4,a3
    800001ee:	01874703          	lbu	a4,24(a4)
    800001f2:	00070b9b          	sext.w	s7,a4

    if(c == C('D')){  // end-of-file
    800001f6:	4691                	li	a3,4
    800001f8:	04db8663          	beq	s7,a3,80000244 <consoleread+0xd6>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    800001fc:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000200:	4685                	li	a3,1
    80000202:	faf40613          	addi	a2,s0,-81
    80000206:	85d2                	mv	a1,s4
    80000208:	8556                	mv	a0,s5
    8000020a:	18c020ef          	jal	80002396 <either_copyout>
    8000020e:	57fd                	li	a5,-1
    80000210:	04f50863          	beq	a0,a5,80000260 <consoleread+0xf2>
      break;

    dst++;
    80000214:	0a05                	addi	s4,s4,1
    --n;
    80000216:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    80000218:	47a9                	li	a5,10
    8000021a:	04fb8d63          	beq	s7,a5,80000274 <consoleread+0x106>
    8000021e:	6be2                	ld	s7,24(sp)
    80000220:	b761                	j	800001a8 <consoleread+0x3a>
        release(&cons.lock);
    80000222:	00012517          	auipc	a0,0x12
    80000226:	08e50513          	addi	a0,a0,142 # 800122b0 <cons>
    8000022a:	23d000ef          	jal	80000c66 <release>
        return -1;
    8000022e:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000230:	60e6                	ld	ra,88(sp)
    80000232:	6446                	ld	s0,80(sp)
    80000234:	64a6                	ld	s1,72(sp)
    80000236:	6906                	ld	s2,64(sp)
    80000238:	79e2                	ld	s3,56(sp)
    8000023a:	7a42                	ld	s4,48(sp)
    8000023c:	7aa2                	ld	s5,40(sp)
    8000023e:	7b02                	ld	s6,32(sp)
    80000240:	6125                	addi	sp,sp,96
    80000242:	8082                	ret
      if(n < target){
    80000244:	0009871b          	sext.w	a4,s3
    80000248:	01677a63          	bgeu	a4,s6,8000025c <consoleread+0xee>
        cons.r--;
    8000024c:	00012717          	auipc	a4,0x12
    80000250:	0ef72e23          	sw	a5,252(a4) # 80012348 <cons+0x98>
    80000254:	6be2                	ld	s7,24(sp)
    80000256:	a031                	j	80000262 <consoleread+0xf4>
    80000258:	ec5e                	sd	s7,24(sp)
    8000025a:	bfbd                	j	800001d8 <consoleread+0x6a>
    8000025c:	6be2                	ld	s7,24(sp)
    8000025e:	a011                	j	80000262 <consoleread+0xf4>
    80000260:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    80000262:	00012517          	auipc	a0,0x12
    80000266:	04e50513          	addi	a0,a0,78 # 800122b0 <cons>
    8000026a:	1fd000ef          	jal	80000c66 <release>
  return target - n;
    8000026e:	413b053b          	subw	a0,s6,s3
    80000272:	bf7d                	j	80000230 <consoleread+0xc2>
    80000274:	6be2                	ld	s7,24(sp)
    80000276:	b7f5                	j	80000262 <consoleread+0xf4>

0000000080000278 <consputc>:
{
    80000278:	1141                	addi	sp,sp,-16
    8000027a:	e406                	sd	ra,8(sp)
    8000027c:	e022                	sd	s0,0(sp)
    8000027e:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    80000280:	10000793          	li	a5,256
    80000284:	00f50863          	beq	a0,a5,80000294 <consputc+0x1c>
    uartputc_sync(c);
    80000288:	6a4000ef          	jal	8000092c <uartputc_sync>
}
    8000028c:	60a2                	ld	ra,8(sp)
    8000028e:	6402                	ld	s0,0(sp)
    80000290:	0141                	addi	sp,sp,16
    80000292:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    80000294:	4521                	li	a0,8
    80000296:	696000ef          	jal	8000092c <uartputc_sync>
    8000029a:	02000513          	li	a0,32
    8000029e:	68e000ef          	jal	8000092c <uartputc_sync>
    800002a2:	4521                	li	a0,8
    800002a4:	688000ef          	jal	8000092c <uartputc_sync>
    800002a8:	b7d5                	j	8000028c <consputc+0x14>

00000000800002aa <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002aa:	1101                	addi	sp,sp,-32
    800002ac:	ec06                	sd	ra,24(sp)
    800002ae:	e822                	sd	s0,16(sp)
    800002b0:	e426                	sd	s1,8(sp)
    800002b2:	1000                	addi	s0,sp,32
    800002b4:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002b6:	00012517          	auipc	a0,0x12
    800002ba:	ffa50513          	addi	a0,a0,-6 # 800122b0 <cons>
    800002be:	111000ef          	jal	80000bce <acquire>

  switch(c){
    800002c2:	47d5                	li	a5,21
    800002c4:	08f48f63          	beq	s1,a5,80000362 <consoleintr+0xb8>
    800002c8:	0297c563          	blt	a5,s1,800002f2 <consoleintr+0x48>
    800002cc:	47a1                	li	a5,8
    800002ce:	0ef48463          	beq	s1,a5,800003b6 <consoleintr+0x10c>
    800002d2:	47c1                	li	a5,16
    800002d4:	10f49563          	bne	s1,a5,800003de <consoleintr+0x134>
  case C('P'):  // Print process list.
    procdump();
    800002d8:	152020ef          	jal	8000242a <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800002dc:	00012517          	auipc	a0,0x12
    800002e0:	fd450513          	addi	a0,a0,-44 # 800122b0 <cons>
    800002e4:	183000ef          	jal	80000c66 <release>
}
    800002e8:	60e2                	ld	ra,24(sp)
    800002ea:	6442                	ld	s0,16(sp)
    800002ec:	64a2                	ld	s1,8(sp)
    800002ee:	6105                	addi	sp,sp,32
    800002f0:	8082                	ret
  switch(c){
    800002f2:	07f00793          	li	a5,127
    800002f6:	0cf48063          	beq	s1,a5,800003b6 <consoleintr+0x10c>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800002fa:	00012717          	auipc	a4,0x12
    800002fe:	fb670713          	addi	a4,a4,-74 # 800122b0 <cons>
    80000302:	0a072783          	lw	a5,160(a4)
    80000306:	09872703          	lw	a4,152(a4)
    8000030a:	9f99                	subw	a5,a5,a4
    8000030c:	07f00713          	li	a4,127
    80000310:	fcf766e3          	bltu	a4,a5,800002dc <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80000314:	47b5                	li	a5,13
    80000316:	0cf48763          	beq	s1,a5,800003e4 <consoleintr+0x13a>
      consputc(c);
    8000031a:	8526                	mv	a0,s1
    8000031c:	f5dff0ef          	jal	80000278 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000320:	00012797          	auipc	a5,0x12
    80000324:	f9078793          	addi	a5,a5,-112 # 800122b0 <cons>
    80000328:	0a07a683          	lw	a3,160(a5)
    8000032c:	0016871b          	addiw	a4,a3,1
    80000330:	0007061b          	sext.w	a2,a4
    80000334:	0ae7a023          	sw	a4,160(a5)
    80000338:	07f6f693          	andi	a3,a3,127
    8000033c:	97b6                	add	a5,a5,a3
    8000033e:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    80000342:	47a9                	li	a5,10
    80000344:	0cf48563          	beq	s1,a5,8000040e <consoleintr+0x164>
    80000348:	4791                	li	a5,4
    8000034a:	0cf48263          	beq	s1,a5,8000040e <consoleintr+0x164>
    8000034e:	00012797          	auipc	a5,0x12
    80000352:	ffa7a783          	lw	a5,-6(a5) # 80012348 <cons+0x98>
    80000356:	9f1d                	subw	a4,a4,a5
    80000358:	08000793          	li	a5,128
    8000035c:	f8f710e3          	bne	a4,a5,800002dc <consoleintr+0x32>
    80000360:	a07d                	j	8000040e <consoleintr+0x164>
    80000362:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    80000364:	00012717          	auipc	a4,0x12
    80000368:	f4c70713          	addi	a4,a4,-180 # 800122b0 <cons>
    8000036c:	0a072783          	lw	a5,160(a4)
    80000370:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000374:	00012497          	auipc	s1,0x12
    80000378:	f3c48493          	addi	s1,s1,-196 # 800122b0 <cons>
    while(cons.e != cons.w &&
    8000037c:	4929                	li	s2,10
    8000037e:	02f70863          	beq	a4,a5,800003ae <consoleintr+0x104>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000382:	37fd                	addiw	a5,a5,-1
    80000384:	07f7f713          	andi	a4,a5,127
    80000388:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    8000038a:	01874703          	lbu	a4,24(a4)
    8000038e:	03270263          	beq	a4,s2,800003b2 <consoleintr+0x108>
      cons.e--;
    80000392:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    80000396:	10000513          	li	a0,256
    8000039a:	edfff0ef          	jal	80000278 <consputc>
    while(cons.e != cons.w &&
    8000039e:	0a04a783          	lw	a5,160(s1)
    800003a2:	09c4a703          	lw	a4,156(s1)
    800003a6:	fcf71ee3          	bne	a4,a5,80000382 <consoleintr+0xd8>
    800003aa:	6902                	ld	s2,0(sp)
    800003ac:	bf05                	j	800002dc <consoleintr+0x32>
    800003ae:	6902                	ld	s2,0(sp)
    800003b0:	b735                	j	800002dc <consoleintr+0x32>
    800003b2:	6902                	ld	s2,0(sp)
    800003b4:	b725                	j	800002dc <consoleintr+0x32>
    if(cons.e != cons.w){
    800003b6:	00012717          	auipc	a4,0x12
    800003ba:	efa70713          	addi	a4,a4,-262 # 800122b0 <cons>
    800003be:	0a072783          	lw	a5,160(a4)
    800003c2:	09c72703          	lw	a4,156(a4)
    800003c6:	f0f70be3          	beq	a4,a5,800002dc <consoleintr+0x32>
      cons.e--;
    800003ca:	37fd                	addiw	a5,a5,-1
    800003cc:	00012717          	auipc	a4,0x12
    800003d0:	f8f72223          	sw	a5,-124(a4) # 80012350 <cons+0xa0>
      consputc(BACKSPACE);
    800003d4:	10000513          	li	a0,256
    800003d8:	ea1ff0ef          	jal	80000278 <consputc>
    800003dc:	b701                	j	800002dc <consoleintr+0x32>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800003de:	ee048fe3          	beqz	s1,800002dc <consoleintr+0x32>
    800003e2:	bf21                	j	800002fa <consoleintr+0x50>
      consputc(c);
    800003e4:	4529                	li	a0,10
    800003e6:	e93ff0ef          	jal	80000278 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003ea:	00012797          	auipc	a5,0x12
    800003ee:	ec678793          	addi	a5,a5,-314 # 800122b0 <cons>
    800003f2:	0a07a703          	lw	a4,160(a5)
    800003f6:	0017069b          	addiw	a3,a4,1
    800003fa:	0006861b          	sext.w	a2,a3
    800003fe:	0ad7a023          	sw	a3,160(a5)
    80000402:	07f77713          	andi	a4,a4,127
    80000406:	97ba                	add	a5,a5,a4
    80000408:	4729                	li	a4,10
    8000040a:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000040e:	00012797          	auipc	a5,0x12
    80000412:	f2c7af23          	sw	a2,-194(a5) # 8001234c <cons+0x9c>
        wakeup(&cons.r);
    80000416:	00012517          	auipc	a0,0x12
    8000041a:	f3250513          	addi	a0,a0,-206 # 80012348 <cons+0x98>
    8000041e:	469010ef          	jal	80002086 <wakeup>
    80000422:	bd6d                	j	800002dc <consoleintr+0x32>

0000000080000424 <consoleinit>:

void
consoleinit(void)
{
    80000424:	1141                	addi	sp,sp,-16
    80000426:	e406                	sd	ra,8(sp)
    80000428:	e022                	sd	s0,0(sp)
    8000042a:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000042c:	00007597          	auipc	a1,0x7
    80000430:	bd458593          	addi	a1,a1,-1068 # 80007000 <etext>
    80000434:	00012517          	auipc	a0,0x12
    80000438:	e7c50513          	addi	a0,a0,-388 # 800122b0 <cons>
    8000043c:	712000ef          	jal	80000b4e <initlock>

  uartinit();
    80000440:	400000ef          	jal	80000840 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000444:	00023797          	auipc	a5,0x23
    80000448:	9fc78793          	addi	a5,a5,-1540 # 80022e40 <devsw>
    8000044c:	00000717          	auipc	a4,0x0
    80000450:	d2270713          	addi	a4,a4,-734 # 8000016e <consoleread>
    80000454:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000456:	00000717          	auipc	a4,0x0
    8000045a:	c7a70713          	addi	a4,a4,-902 # 800000d0 <consolewrite>
    8000045e:	ef98                	sd	a4,24(a5)
}
    80000460:	60a2                	ld	ra,8(sp)
    80000462:	6402                	ld	s0,0(sp)
    80000464:	0141                	addi	sp,sp,16
    80000466:	8082                	ret

0000000080000468 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000468:	7139                	addi	sp,sp,-64
    8000046a:	fc06                	sd	ra,56(sp)
    8000046c:	f822                	sd	s0,48(sp)
    8000046e:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if(sign && (sign = (xx < 0)))
    80000470:	c219                	beqz	a2,80000476 <printint+0xe>
    80000472:	08054063          	bltz	a0,800004f2 <printint+0x8a>
    x = -xx;
  else
    x = xx;
    80000476:	4881                	li	a7,0
    80000478:	fc840693          	addi	a3,s0,-56

  i = 0;
    8000047c:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
    8000047e:	00007617          	auipc	a2,0x7
    80000482:	2d260613          	addi	a2,a2,722 # 80007750 <digits>
    80000486:	883e                	mv	a6,a5
    80000488:	2785                	addiw	a5,a5,1
    8000048a:	02b57733          	remu	a4,a0,a1
    8000048e:	9732                	add	a4,a4,a2
    80000490:	00074703          	lbu	a4,0(a4)
    80000494:	00e68023          	sb	a4,0(a3)
  } while((x /= base) != 0);
    80000498:	872a                	mv	a4,a0
    8000049a:	02b55533          	divu	a0,a0,a1
    8000049e:	0685                	addi	a3,a3,1
    800004a0:	feb773e3          	bgeu	a4,a1,80000486 <printint+0x1e>

  if(sign)
    800004a4:	00088a63          	beqz	a7,800004b8 <printint+0x50>
    buf[i++] = '-';
    800004a8:	1781                	addi	a5,a5,-32
    800004aa:	97a2                	add	a5,a5,s0
    800004ac:	02d00713          	li	a4,45
    800004b0:	fee78423          	sb	a4,-24(a5)
    800004b4:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
    800004b8:	02f05963          	blez	a5,800004ea <printint+0x82>
    800004bc:	f426                	sd	s1,40(sp)
    800004be:	f04a                	sd	s2,32(sp)
    800004c0:	fc840713          	addi	a4,s0,-56
    800004c4:	00f704b3          	add	s1,a4,a5
    800004c8:	fff70913          	addi	s2,a4,-1
    800004cc:	993e                	add	s2,s2,a5
    800004ce:	37fd                	addiw	a5,a5,-1
    800004d0:	1782                	slli	a5,a5,0x20
    800004d2:	9381                	srli	a5,a5,0x20
    800004d4:	40f90933          	sub	s2,s2,a5
    consputc(buf[i]);
    800004d8:	fff4c503          	lbu	a0,-1(s1)
    800004dc:	d9dff0ef          	jal	80000278 <consputc>
  while(--i >= 0)
    800004e0:	14fd                	addi	s1,s1,-1
    800004e2:	ff249be3          	bne	s1,s2,800004d8 <printint+0x70>
    800004e6:	74a2                	ld	s1,40(sp)
    800004e8:	7902                	ld	s2,32(sp)
}
    800004ea:	70e2                	ld	ra,56(sp)
    800004ec:	7442                	ld	s0,48(sp)
    800004ee:	6121                	addi	sp,sp,64
    800004f0:	8082                	ret
    x = -xx;
    800004f2:	40a00533          	neg	a0,a0
  if(sign && (sign = (xx < 0)))
    800004f6:	4885                	li	a7,1
    x = -xx;
    800004f8:	b741                	j	80000478 <printint+0x10>

00000000800004fa <printf>:
}

// Print to the console.
int
printf(char *fmt, ...)
{
    800004fa:	7131                	addi	sp,sp,-192
    800004fc:	fc86                	sd	ra,120(sp)
    800004fe:	f8a2                	sd	s0,112(sp)
    80000500:	e8d2                	sd	s4,80(sp)
    80000502:	0100                	addi	s0,sp,128
    80000504:	8a2a                	mv	s4,a0
    80000506:	e40c                	sd	a1,8(s0)
    80000508:	e810                	sd	a2,16(s0)
    8000050a:	ec14                	sd	a3,24(s0)
    8000050c:	f018                	sd	a4,32(s0)
    8000050e:	f41c                	sd	a5,40(s0)
    80000510:	03043823          	sd	a6,48(s0)
    80000514:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if(panicking == 0)
    80000518:	0000a797          	auipc	a5,0xa
    8000051c:	d6c7a783          	lw	a5,-660(a5) # 8000a284 <panicking>
    80000520:	c3a1                	beqz	a5,80000560 <printf+0x66>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000522:	00840793          	addi	a5,s0,8
    80000526:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    8000052a:	000a4503          	lbu	a0,0(s4)
    8000052e:	28050763          	beqz	a0,800007bc <printf+0x2c2>
    80000532:	f4a6                	sd	s1,104(sp)
    80000534:	f0ca                	sd	s2,96(sp)
    80000536:	ecce                	sd	s3,88(sp)
    80000538:	e4d6                	sd	s5,72(sp)
    8000053a:	e0da                	sd	s6,64(sp)
    8000053c:	f862                	sd	s8,48(sp)
    8000053e:	f466                	sd	s9,40(sp)
    80000540:	f06a                	sd	s10,32(sp)
    80000542:	ec6e                	sd	s11,24(sp)
    80000544:	4981                	li	s3,0
    if(cx != '%'){
    80000546:	02500a93          	li	s5,37
    i++;
    c0 = fmt[i+0] & 0xff;
    c1 = c2 = 0;
    if(c0) c1 = fmt[i+1] & 0xff;
    if(c1) c2 = fmt[i+2] & 0xff;
    if(c0 == 'd'){
    8000054a:	06400b13          	li	s6,100
      printint(va_arg(ap, int), 10, 1);
    } else if(c0 == 'l' && c1 == 'd'){
    8000054e:	06c00c13          	li	s8,108
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if(c0 == 'u'){
    80000552:	07500c93          	li	s9,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if(c0 == 'x'){
    80000556:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if(c0 == 'p'){
    8000055a:	07000d93          	li	s11,112
    8000055e:	a01d                	j	80000584 <printf+0x8a>
    acquire(&pr.lock);
    80000560:	00012517          	auipc	a0,0x12
    80000564:	df850513          	addi	a0,a0,-520 # 80012358 <pr>
    80000568:	666000ef          	jal	80000bce <acquire>
    8000056c:	bf5d                	j	80000522 <printf+0x28>
      consputc(cx);
    8000056e:	d0bff0ef          	jal	80000278 <consputc>
      continue;
    80000572:	84ce                	mv	s1,s3
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80000574:	0014899b          	addiw	s3,s1,1
    80000578:	013a07b3          	add	a5,s4,s3
    8000057c:	0007c503          	lbu	a0,0(a5)
    80000580:	20050b63          	beqz	a0,80000796 <printf+0x29c>
    if(cx != '%'){
    80000584:	ff5515e3          	bne	a0,s5,8000056e <printf+0x74>
    i++;
    80000588:	0019849b          	addiw	s1,s3,1
    c0 = fmt[i+0] & 0xff;
    8000058c:	009a07b3          	add	a5,s4,s1
    80000590:	0007c903          	lbu	s2,0(a5)
    if(c0) c1 = fmt[i+1] & 0xff;
    80000594:	20090b63          	beqz	s2,800007aa <printf+0x2b0>
    80000598:	0017c783          	lbu	a5,1(a5)
    c1 = c2 = 0;
    8000059c:	86be                	mv	a3,a5
    if(c1) c2 = fmt[i+2] & 0xff;
    8000059e:	c789                	beqz	a5,800005a8 <printf+0xae>
    800005a0:	009a0733          	add	a4,s4,s1
    800005a4:	00274683          	lbu	a3,2(a4)
    if(c0 == 'd'){
    800005a8:	03690963          	beq	s2,s6,800005da <printf+0xe0>
    } else if(c0 == 'l' && c1 == 'd'){
    800005ac:	05890363          	beq	s2,s8,800005f2 <printf+0xf8>
    } else if(c0 == 'u'){
    800005b0:	0d990663          	beq	s2,s9,8000067c <printf+0x182>
    } else if(c0 == 'x'){
    800005b4:	11a90d63          	beq	s2,s10,800006ce <printf+0x1d4>
    } else if(c0 == 'p'){
    800005b8:	15b90663          	beq	s2,s11,80000704 <printf+0x20a>
      printptr(va_arg(ap, uint64));
    } else if(c0 == 'c'){
    800005bc:	06300793          	li	a5,99
    800005c0:	18f90563          	beq	s2,a5,8000074a <printf+0x250>
      consputc(va_arg(ap, uint));
    } else if(c0 == 's'){
    800005c4:	07300793          	li	a5,115
    800005c8:	18f90b63          	beq	s2,a5,8000075e <printf+0x264>
      if((s = va_arg(ap, char*)) == 0)
        s = "(null)";
      for(; *s; s++)
        consputc(*s);
    } else if(c0 == '%'){
    800005cc:	03591b63          	bne	s2,s5,80000602 <printf+0x108>
      consputc('%');
    800005d0:	02500513          	li	a0,37
    800005d4:	ca5ff0ef          	jal	80000278 <consputc>
    800005d8:	bf71                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, int), 10, 1);
    800005da:	f8843783          	ld	a5,-120(s0)
    800005de:	00878713          	addi	a4,a5,8
    800005e2:	f8e43423          	sd	a4,-120(s0)
    800005e6:	4605                	li	a2,1
    800005e8:	45a9                	li	a1,10
    800005ea:	4388                	lw	a0,0(a5)
    800005ec:	e7dff0ef          	jal	80000468 <printint>
    800005f0:	b751                	j	80000574 <printf+0x7a>
    } else if(c0 == 'l' && c1 == 'd'){
    800005f2:	01678f63          	beq	a5,s6,80000610 <printf+0x116>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800005f6:	03878b63          	beq	a5,s8,8000062c <printf+0x132>
    } else if(c0 == 'l' && c1 == 'u'){
    800005fa:	09978e63          	beq	a5,s9,80000696 <printf+0x19c>
    } else if(c0 == 'l' && c1 == 'x'){
    800005fe:	0fa78563          	beq	a5,s10,800006e8 <printf+0x1ee>
    } else if(c0 == 0){
      break;
    } else {
      // Print unknown % sequence to draw attention.
      consputc('%');
    80000602:	8556                	mv	a0,s5
    80000604:	c75ff0ef          	jal	80000278 <consputc>
      consputc(c0);
    80000608:	854a                	mv	a0,s2
    8000060a:	c6fff0ef          	jal	80000278 <consputc>
    8000060e:	b79d                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000610:	f8843783          	ld	a5,-120(s0)
    80000614:	00878713          	addi	a4,a5,8
    80000618:	f8e43423          	sd	a4,-120(s0)
    8000061c:	4605                	li	a2,1
    8000061e:	45a9                	li	a1,10
    80000620:	6388                	ld	a0,0(a5)
    80000622:	e47ff0ef          	jal	80000468 <printint>
      i += 1;
    80000626:	0029849b          	addiw	s1,s3,2
    8000062a:	b7a9                	j	80000574 <printf+0x7a>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    8000062c:	06400793          	li	a5,100
    80000630:	02f68863          	beq	a3,a5,80000660 <printf+0x166>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    80000634:	07500793          	li	a5,117
    80000638:	06f68d63          	beq	a3,a5,800006b2 <printf+0x1b8>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    8000063c:	07800793          	li	a5,120
    80000640:	fcf691e3          	bne	a3,a5,80000602 <printf+0x108>
      printint(va_arg(ap, uint64), 16, 0);
    80000644:	f8843783          	ld	a5,-120(s0)
    80000648:	00878713          	addi	a4,a5,8
    8000064c:	f8e43423          	sd	a4,-120(s0)
    80000650:	4601                	li	a2,0
    80000652:	45c1                	li	a1,16
    80000654:	6388                	ld	a0,0(a5)
    80000656:	e13ff0ef          	jal	80000468 <printint>
      i += 2;
    8000065a:	0039849b          	addiw	s1,s3,3
    8000065e:	bf19                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000660:	f8843783          	ld	a5,-120(s0)
    80000664:	00878713          	addi	a4,a5,8
    80000668:	f8e43423          	sd	a4,-120(s0)
    8000066c:	4605                	li	a2,1
    8000066e:	45a9                	li	a1,10
    80000670:	6388                	ld	a0,0(a5)
    80000672:	df7ff0ef          	jal	80000468 <printint>
      i += 2;
    80000676:	0039849b          	addiw	s1,s3,3
    8000067a:	bded                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint32), 10, 0);
    8000067c:	f8843783          	ld	a5,-120(s0)
    80000680:	00878713          	addi	a4,a5,8
    80000684:	f8e43423          	sd	a4,-120(s0)
    80000688:	4601                	li	a2,0
    8000068a:	45a9                	li	a1,10
    8000068c:	0007e503          	lwu	a0,0(a5)
    80000690:	dd9ff0ef          	jal	80000468 <printint>
    80000694:	b5c5                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    80000696:	f8843783          	ld	a5,-120(s0)
    8000069a:	00878713          	addi	a4,a5,8
    8000069e:	f8e43423          	sd	a4,-120(s0)
    800006a2:	4601                	li	a2,0
    800006a4:	45a9                	li	a1,10
    800006a6:	6388                	ld	a0,0(a5)
    800006a8:	dc1ff0ef          	jal	80000468 <printint>
      i += 1;
    800006ac:	0029849b          	addiw	s1,s3,2
    800006b0:	b5d1                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    800006b2:	f8843783          	ld	a5,-120(s0)
    800006b6:	00878713          	addi	a4,a5,8
    800006ba:	f8e43423          	sd	a4,-120(s0)
    800006be:	4601                	li	a2,0
    800006c0:	45a9                	li	a1,10
    800006c2:	6388                	ld	a0,0(a5)
    800006c4:	da5ff0ef          	jal	80000468 <printint>
      i += 2;
    800006c8:	0039849b          	addiw	s1,s3,3
    800006cc:	b565                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint32), 16, 0);
    800006ce:	f8843783          	ld	a5,-120(s0)
    800006d2:	00878713          	addi	a4,a5,8
    800006d6:	f8e43423          	sd	a4,-120(s0)
    800006da:	4601                	li	a2,0
    800006dc:	45c1                	li	a1,16
    800006de:	0007e503          	lwu	a0,0(a5)
    800006e2:	d87ff0ef          	jal	80000468 <printint>
    800006e6:	b579                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 16, 0);
    800006e8:	f8843783          	ld	a5,-120(s0)
    800006ec:	00878713          	addi	a4,a5,8
    800006f0:	f8e43423          	sd	a4,-120(s0)
    800006f4:	4601                	li	a2,0
    800006f6:	45c1                	li	a1,16
    800006f8:	6388                	ld	a0,0(a5)
    800006fa:	d6fff0ef          	jal	80000468 <printint>
      i += 1;
    800006fe:	0029849b          	addiw	s1,s3,2
    80000702:	bd8d                	j	80000574 <printf+0x7a>
    80000704:	fc5e                	sd	s7,56(sp)
      printptr(va_arg(ap, uint64));
    80000706:	f8843783          	ld	a5,-120(s0)
    8000070a:	00878713          	addi	a4,a5,8
    8000070e:	f8e43423          	sd	a4,-120(s0)
    80000712:	0007b983          	ld	s3,0(a5)
  consputc('0');
    80000716:	03000513          	li	a0,48
    8000071a:	b5fff0ef          	jal	80000278 <consputc>
  consputc('x');
    8000071e:	07800513          	li	a0,120
    80000722:	b57ff0ef          	jal	80000278 <consputc>
    80000726:	4941                	li	s2,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80000728:	00007b97          	auipc	s7,0x7
    8000072c:	028b8b93          	addi	s7,s7,40 # 80007750 <digits>
    80000730:	03c9d793          	srli	a5,s3,0x3c
    80000734:	97de                	add	a5,a5,s7
    80000736:	0007c503          	lbu	a0,0(a5)
    8000073a:	b3fff0ef          	jal	80000278 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    8000073e:	0992                	slli	s3,s3,0x4
    80000740:	397d                	addiw	s2,s2,-1
    80000742:	fe0917e3          	bnez	s2,80000730 <printf+0x236>
    80000746:	7be2                	ld	s7,56(sp)
    80000748:	b535                	j	80000574 <printf+0x7a>
      consputc(va_arg(ap, uint));
    8000074a:	f8843783          	ld	a5,-120(s0)
    8000074e:	00878713          	addi	a4,a5,8
    80000752:	f8e43423          	sd	a4,-120(s0)
    80000756:	4388                	lw	a0,0(a5)
    80000758:	b21ff0ef          	jal	80000278 <consputc>
    8000075c:	bd21                	j	80000574 <printf+0x7a>
      if((s = va_arg(ap, char*)) == 0)
    8000075e:	f8843783          	ld	a5,-120(s0)
    80000762:	00878713          	addi	a4,a5,8
    80000766:	f8e43423          	sd	a4,-120(s0)
    8000076a:	0007b903          	ld	s2,0(a5)
    8000076e:	00090d63          	beqz	s2,80000788 <printf+0x28e>
      for(; *s; s++)
    80000772:	00094503          	lbu	a0,0(s2)
    80000776:	de050fe3          	beqz	a0,80000574 <printf+0x7a>
        consputc(*s);
    8000077a:	affff0ef          	jal	80000278 <consputc>
      for(; *s; s++)
    8000077e:	0905                	addi	s2,s2,1
    80000780:	00094503          	lbu	a0,0(s2)
    80000784:	f97d                	bnez	a0,8000077a <printf+0x280>
    80000786:	b3fd                	j	80000574 <printf+0x7a>
        s = "(null)";
    80000788:	00007917          	auipc	s2,0x7
    8000078c:	88090913          	addi	s2,s2,-1920 # 80007008 <etext+0x8>
      for(; *s; s++)
    80000790:	02800513          	li	a0,40
    80000794:	b7dd                	j	8000077a <printf+0x280>
    80000796:	74a6                	ld	s1,104(sp)
    80000798:	7906                	ld	s2,96(sp)
    8000079a:	69e6                	ld	s3,88(sp)
    8000079c:	6aa6                	ld	s5,72(sp)
    8000079e:	6b06                	ld	s6,64(sp)
    800007a0:	7c42                	ld	s8,48(sp)
    800007a2:	7ca2                	ld	s9,40(sp)
    800007a4:	7d02                	ld	s10,32(sp)
    800007a6:	6de2                	ld	s11,24(sp)
    800007a8:	a811                	j	800007bc <printf+0x2c2>
    800007aa:	74a6                	ld	s1,104(sp)
    800007ac:	7906                	ld	s2,96(sp)
    800007ae:	69e6                	ld	s3,88(sp)
    800007b0:	6aa6                	ld	s5,72(sp)
    800007b2:	6b06                	ld	s6,64(sp)
    800007b4:	7c42                	ld	s8,48(sp)
    800007b6:	7ca2                	ld	s9,40(sp)
    800007b8:	7d02                	ld	s10,32(sp)
    800007ba:	6de2                	ld	s11,24(sp)
    }

  }
  va_end(ap);

  if(panicking == 0)
    800007bc:	0000a797          	auipc	a5,0xa
    800007c0:	ac87a783          	lw	a5,-1336(a5) # 8000a284 <panicking>
    800007c4:	c799                	beqz	a5,800007d2 <printf+0x2d8>
    release(&pr.lock);

  return 0;
}
    800007c6:	4501                	li	a0,0
    800007c8:	70e6                	ld	ra,120(sp)
    800007ca:	7446                	ld	s0,112(sp)
    800007cc:	6a46                	ld	s4,80(sp)
    800007ce:	6129                	addi	sp,sp,192
    800007d0:	8082                	ret
    release(&pr.lock);
    800007d2:	00012517          	auipc	a0,0x12
    800007d6:	b8650513          	addi	a0,a0,-1146 # 80012358 <pr>
    800007da:	48c000ef          	jal	80000c66 <release>
  return 0;
    800007de:	b7e5                	j	800007c6 <printf+0x2cc>

00000000800007e0 <panic>:

void
panic(char *s)
{
    800007e0:	1101                	addi	sp,sp,-32
    800007e2:	ec06                	sd	ra,24(sp)
    800007e4:	e822                	sd	s0,16(sp)
    800007e6:	e426                	sd	s1,8(sp)
    800007e8:	e04a                	sd	s2,0(sp)
    800007ea:	1000                	addi	s0,sp,32
    800007ec:	84aa                	mv	s1,a0
  panicking = 1;
    800007ee:	4905                	li	s2,1
    800007f0:	0000a797          	auipc	a5,0xa
    800007f4:	a927aa23          	sw	s2,-1388(a5) # 8000a284 <panicking>
  printf("panic: ");
    800007f8:	00007517          	auipc	a0,0x7
    800007fc:	82050513          	addi	a0,a0,-2016 # 80007018 <etext+0x18>
    80000800:	cfbff0ef          	jal	800004fa <printf>
  printf("%s\n", s);
    80000804:	85a6                	mv	a1,s1
    80000806:	00007517          	auipc	a0,0x7
    8000080a:	81a50513          	addi	a0,a0,-2022 # 80007020 <etext+0x20>
    8000080e:	cedff0ef          	jal	800004fa <printf>
  panicked = 1; // freeze uart output from other CPUs
    80000812:	0000a797          	auipc	a5,0xa
    80000816:	a727a723          	sw	s2,-1426(a5) # 8000a280 <panicked>
  for(;;)
    8000081a:	a001                	j	8000081a <panic+0x3a>

000000008000081c <printfinit>:
    ;
}

void
printfinit(void)
{
    8000081c:	1141                	addi	sp,sp,-16
    8000081e:	e406                	sd	ra,8(sp)
    80000820:	e022                	sd	s0,0(sp)
    80000822:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    80000824:	00007597          	auipc	a1,0x7
    80000828:	80458593          	addi	a1,a1,-2044 # 80007028 <etext+0x28>
    8000082c:	00012517          	auipc	a0,0x12
    80000830:	b2c50513          	addi	a0,a0,-1236 # 80012358 <pr>
    80000834:	31a000ef          	jal	80000b4e <initlock>
}
    80000838:	60a2                	ld	ra,8(sp)
    8000083a:	6402                	ld	s0,0(sp)
    8000083c:	0141                	addi	sp,sp,16
    8000083e:	8082                	ret

0000000080000840 <uartinit>:
extern volatile int panicking; // from printf.c
extern volatile int panicked; // from printf.c

void
uartinit(void)
{
    80000840:	1141                	addi	sp,sp,-16
    80000842:	e406                	sd	ra,8(sp)
    80000844:	e022                	sd	s0,0(sp)
    80000846:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    80000848:	100007b7          	lui	a5,0x10000
    8000084c:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80000850:	10000737          	lui	a4,0x10000
    80000854:	f8000693          	li	a3,-128
    80000858:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    8000085c:	468d                	li	a3,3
    8000085e:	10000637          	lui	a2,0x10000
    80000862:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    80000866:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    8000086a:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    8000086e:	10000737          	lui	a4,0x10000
    80000872:	461d                	li	a2,7
    80000874:	00c70123          	sb	a2,2(a4) # 10000002 <_entry-0x6ffffffe>

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    80000878:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    8000087c:	00006597          	auipc	a1,0x6
    80000880:	7b458593          	addi	a1,a1,1972 # 80007030 <etext+0x30>
    80000884:	00012517          	auipc	a0,0x12
    80000888:	aec50513          	addi	a0,a0,-1300 # 80012370 <tx_lock>
    8000088c:	2c2000ef          	jal	80000b4e <initlock>
}
    80000890:	60a2                	ld	ra,8(sp)
    80000892:	6402                	ld	s0,0(sp)
    80000894:	0141                	addi	sp,sp,16
    80000896:	8082                	ret

0000000080000898 <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    80000898:	715d                	addi	sp,sp,-80
    8000089a:	e486                	sd	ra,72(sp)
    8000089c:	e0a2                	sd	s0,64(sp)
    8000089e:	fc26                	sd	s1,56(sp)
    800008a0:	ec56                	sd	s5,24(sp)
    800008a2:	0880                	addi	s0,sp,80
    800008a4:	8aaa                	mv	s5,a0
    800008a6:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800008a8:	00012517          	auipc	a0,0x12
    800008ac:	ac850513          	addi	a0,a0,-1336 # 80012370 <tx_lock>
    800008b0:	31e000ef          	jal	80000bce <acquire>

  int i = 0;
  while(i < n){ 
    800008b4:	06905063          	blez	s1,80000914 <uartwrite+0x7c>
    800008b8:	f84a                	sd	s2,48(sp)
    800008ba:	f44e                	sd	s3,40(sp)
    800008bc:	f052                	sd	s4,32(sp)
    800008be:	e85a                	sd	s6,16(sp)
    800008c0:	e45e                	sd	s7,8(sp)
    800008c2:	8a56                	mv	s4,s5
    800008c4:	9aa6                	add	s5,s5,s1
    while(tx_busy != 0){
    800008c6:	0000a497          	auipc	s1,0xa
    800008ca:	9c648493          	addi	s1,s1,-1594 # 8000a28c <tx_busy>
      // wait for a UART transmit-complete interrupt
      // to set tx_busy to 0.
      sleep(&tx_chan, &tx_lock);
    800008ce:	00012997          	auipc	s3,0x12
    800008d2:	aa298993          	addi	s3,s3,-1374 # 80012370 <tx_lock>
    800008d6:	0000a917          	auipc	s2,0xa
    800008da:	9b290913          	addi	s2,s2,-1614 # 8000a288 <tx_chan>
    }   
      
    WriteReg(THR, buf[i]);
    800008de:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    800008e2:	4b05                	li	s6,1
    800008e4:	a005                	j	80000904 <uartwrite+0x6c>
      sleep(&tx_chan, &tx_lock);
    800008e6:	85ce                	mv	a1,s3
    800008e8:	854a                	mv	a0,s2
    800008ea:	750010ef          	jal	8000203a <sleep>
    while(tx_busy != 0){
    800008ee:	409c                	lw	a5,0(s1)
    800008f0:	fbfd                	bnez	a5,800008e6 <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    800008f2:	000a4783          	lbu	a5,0(s4)
    800008f6:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    800008fa:	0164a023          	sw	s6,0(s1)
  while(i < n){ 
    800008fe:	0a05                	addi	s4,s4,1
    80000900:	015a0563          	beq	s4,s5,8000090a <uartwrite+0x72>
    while(tx_busy != 0){
    80000904:	409c                	lw	a5,0(s1)
    80000906:	f3e5                	bnez	a5,800008e6 <uartwrite+0x4e>
    80000908:	b7ed                	j	800008f2 <uartwrite+0x5a>
    8000090a:	7942                	ld	s2,48(sp)
    8000090c:	79a2                	ld	s3,40(sp)
    8000090e:	7a02                	ld	s4,32(sp)
    80000910:	6b42                	ld	s6,16(sp)
    80000912:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80000914:	00012517          	auipc	a0,0x12
    80000918:	a5c50513          	addi	a0,a0,-1444 # 80012370 <tx_lock>
    8000091c:	34a000ef          	jal	80000c66 <release>
}
    80000920:	60a6                	ld	ra,72(sp)
    80000922:	6406                	ld	s0,64(sp)
    80000924:	74e2                	ld	s1,56(sp)
    80000926:	6ae2                	ld	s5,24(sp)
    80000928:	6161                	addi	sp,sp,80
    8000092a:	8082                	ret

000000008000092c <uartputc_sync>:
// interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    8000092c:	1101                	addi	sp,sp,-32
    8000092e:	ec06                	sd	ra,24(sp)
    80000930:	e822                	sd	s0,16(sp)
    80000932:	e426                	sd	s1,8(sp)
    80000934:	1000                	addi	s0,sp,32
    80000936:	84aa                	mv	s1,a0
  if(panicking == 0)
    80000938:	0000a797          	auipc	a5,0xa
    8000093c:	94c7a783          	lw	a5,-1716(a5) # 8000a284 <panicking>
    80000940:	cf95                	beqz	a5,8000097c <uartputc_sync+0x50>
    push_off();

  if(panicked){
    80000942:	0000a797          	auipc	a5,0xa
    80000946:	93e7a783          	lw	a5,-1730(a5) # 8000a280 <panicked>
    8000094a:	ef85                	bnez	a5,80000982 <uartputc_sync+0x56>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000094c:	10000737          	lui	a4,0x10000
    80000950:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000952:	00074783          	lbu	a5,0(a4)
    80000956:	0207f793          	andi	a5,a5,32
    8000095a:	dfe5                	beqz	a5,80000952 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    8000095c:	0ff4f513          	zext.b	a0,s1
    80000960:	100007b7          	lui	a5,0x10000
    80000964:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if(panicking == 0)
    80000968:	0000a797          	auipc	a5,0xa
    8000096c:	91c7a783          	lw	a5,-1764(a5) # 8000a284 <panicking>
    80000970:	cb91                	beqz	a5,80000984 <uartputc_sync+0x58>
    pop_off();
}
    80000972:	60e2                	ld	ra,24(sp)
    80000974:	6442                	ld	s0,16(sp)
    80000976:	64a2                	ld	s1,8(sp)
    80000978:	6105                	addi	sp,sp,32
    8000097a:	8082                	ret
    push_off();
    8000097c:	212000ef          	jal	80000b8e <push_off>
    80000980:	b7c9                	j	80000942 <uartputc_sync+0x16>
    for(;;)
    80000982:	a001                	j	80000982 <uartputc_sync+0x56>
    pop_off();
    80000984:	28e000ef          	jal	80000c12 <pop_off>
}
    80000988:	b7ed                	j	80000972 <uartputc_sync+0x46>

000000008000098a <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    8000098a:	1141                	addi	sp,sp,-16
    8000098c:	e422                	sd	s0,8(sp)
    8000098e:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & LSR_RX_READY){
    80000990:	100007b7          	lui	a5,0x10000
    80000994:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    80000996:	0007c783          	lbu	a5,0(a5)
    8000099a:	8b85                	andi	a5,a5,1
    8000099c:	cb81                	beqz	a5,800009ac <uartgetc+0x22>
    // input data is ready.
    return ReadReg(RHR);
    8000099e:	100007b7          	lui	a5,0x10000
    800009a2:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009a6:	6422                	ld	s0,8(sp)
    800009a8:	0141                	addi	sp,sp,16
    800009aa:	8082                	ret
    return -1;
    800009ac:	557d                	li	a0,-1
    800009ae:	bfe5                	j	800009a6 <uartgetc+0x1c>

00000000800009b0 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009b0:	1101                	addi	sp,sp,-32
    800009b2:	ec06                	sd	ra,24(sp)
    800009b4:	e822                	sd	s0,16(sp)
    800009b6:	e426                	sd	s1,8(sp)
    800009b8:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    800009ba:	100007b7          	lui	a5,0x10000
    800009be:	0789                	addi	a5,a5,2 # 10000002 <_entry-0x6ffffffe>
    800009c0:	0007c783          	lbu	a5,0(a5)

  acquire(&tx_lock);
    800009c4:	00012517          	auipc	a0,0x12
    800009c8:	9ac50513          	addi	a0,a0,-1620 # 80012370 <tx_lock>
    800009cc:	202000ef          	jal	80000bce <acquire>
  if(ReadReg(LSR) & LSR_TX_IDLE){
    800009d0:	100007b7          	lui	a5,0x10000
    800009d4:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    800009d6:	0007c783          	lbu	a5,0(a5)
    800009da:	0207f793          	andi	a5,a5,32
    800009de:	eb89                	bnez	a5,800009f0 <uartintr+0x40>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    800009e0:	00012517          	auipc	a0,0x12
    800009e4:	99050513          	addi	a0,a0,-1648 # 80012370 <tx_lock>
    800009e8:	27e000ef          	jal	80000c66 <release>

  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    800009ec:	54fd                	li	s1,-1
    800009ee:	a831                	j	80000a0a <uartintr+0x5a>
    tx_busy = 0;
    800009f0:	0000a797          	auipc	a5,0xa
    800009f4:	8807ae23          	sw	zero,-1892(a5) # 8000a28c <tx_busy>
    wakeup(&tx_chan);
    800009f8:	0000a517          	auipc	a0,0xa
    800009fc:	89050513          	addi	a0,a0,-1904 # 8000a288 <tx_chan>
    80000a00:	686010ef          	jal	80002086 <wakeup>
    80000a04:	bff1                	j	800009e0 <uartintr+0x30>
      break;
    consoleintr(c);
    80000a06:	8a5ff0ef          	jal	800002aa <consoleintr>
    int c = uartgetc();
    80000a0a:	f81ff0ef          	jal	8000098a <uartgetc>
    if(c == -1)
    80000a0e:	fe951ce3          	bne	a0,s1,80000a06 <uartintr+0x56>
  }
}
    80000a12:	60e2                	ld	ra,24(sp)
    80000a14:	6442                	ld	s0,16(sp)
    80000a16:	64a2                	ld	s1,8(sp)
    80000a18:	6105                	addi	sp,sp,32
    80000a1a:	8082                	ret

0000000080000a1c <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a1c:	1101                	addi	sp,sp,-32
    80000a1e:	ec06                	sd	ra,24(sp)
    80000a20:	e822                	sd	s0,16(sp)
    80000a22:	e426                	sd	s1,8(sp)
    80000a24:	e04a                	sd	s2,0(sp)
    80000a26:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000a28:	03451793          	slli	a5,a0,0x34
    80000a2c:	e7a9                	bnez	a5,80000a76 <kfree+0x5a>
    80000a2e:	84aa                	mv	s1,a0
    80000a30:	00023797          	auipc	a5,0x23
    80000a34:	5a878793          	addi	a5,a5,1448 # 80023fd8 <end>
    80000a38:	02f56f63          	bltu	a0,a5,80000a76 <kfree+0x5a>
    80000a3c:	47c5                	li	a5,17
    80000a3e:	07ee                	slli	a5,a5,0x1b
    80000a40:	02f57b63          	bgeu	a0,a5,80000a76 <kfree+0x5a>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a44:	6605                	lui	a2,0x1
    80000a46:	4585                	li	a1,1
    80000a48:	25a000ef          	jal	80000ca2 <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a4c:	00012917          	auipc	s2,0x12
    80000a50:	93c90913          	addi	s2,s2,-1732 # 80012388 <kmem>
    80000a54:	854a                	mv	a0,s2
    80000a56:	178000ef          	jal	80000bce <acquire>
  r->next = kmem.freelist;
    80000a5a:	01893783          	ld	a5,24(s2)
    80000a5e:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a60:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a64:	854a                	mv	a0,s2
    80000a66:	200000ef          	jal	80000c66 <release>
}
    80000a6a:	60e2                	ld	ra,24(sp)
    80000a6c:	6442                	ld	s0,16(sp)
    80000a6e:	64a2                	ld	s1,8(sp)
    80000a70:	6902                	ld	s2,0(sp)
    80000a72:	6105                	addi	sp,sp,32
    80000a74:	8082                	ret
    panic("kfree");
    80000a76:	00006517          	auipc	a0,0x6
    80000a7a:	5c250513          	addi	a0,a0,1474 # 80007038 <etext+0x38>
    80000a7e:	d63ff0ef          	jal	800007e0 <panic>

0000000080000a82 <freerange>:
{
    80000a82:	7179                	addi	sp,sp,-48
    80000a84:	f406                	sd	ra,40(sp)
    80000a86:	f022                	sd	s0,32(sp)
    80000a88:	ec26                	sd	s1,24(sp)
    80000a8a:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000a8c:	6785                	lui	a5,0x1
    80000a8e:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000a92:	00e504b3          	add	s1,a0,a4
    80000a96:	777d                	lui	a4,0xfffff
    80000a98:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a9a:	94be                	add	s1,s1,a5
    80000a9c:	0295e263          	bltu	a1,s1,80000ac0 <freerange+0x3e>
    80000aa0:	e84a                	sd	s2,16(sp)
    80000aa2:	e44e                	sd	s3,8(sp)
    80000aa4:	e052                	sd	s4,0(sp)
    80000aa6:	892e                	mv	s2,a1
    kfree(p);
    80000aa8:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000aaa:	6985                	lui	s3,0x1
    kfree(p);
    80000aac:	01448533          	add	a0,s1,s4
    80000ab0:	f6dff0ef          	jal	80000a1c <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ab4:	94ce                	add	s1,s1,s3
    80000ab6:	fe997be3          	bgeu	s2,s1,80000aac <freerange+0x2a>
    80000aba:	6942                	ld	s2,16(sp)
    80000abc:	69a2                	ld	s3,8(sp)
    80000abe:	6a02                	ld	s4,0(sp)
}
    80000ac0:	70a2                	ld	ra,40(sp)
    80000ac2:	7402                	ld	s0,32(sp)
    80000ac4:	64e2                	ld	s1,24(sp)
    80000ac6:	6145                	addi	sp,sp,48
    80000ac8:	8082                	ret

0000000080000aca <kinit>:
{
    80000aca:	1141                	addi	sp,sp,-16
    80000acc:	e406                	sd	ra,8(sp)
    80000ace:	e022                	sd	s0,0(sp)
    80000ad0:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000ad2:	00006597          	auipc	a1,0x6
    80000ad6:	56e58593          	addi	a1,a1,1390 # 80007040 <etext+0x40>
    80000ada:	00012517          	auipc	a0,0x12
    80000ade:	8ae50513          	addi	a0,a0,-1874 # 80012388 <kmem>
    80000ae2:	06c000ef          	jal	80000b4e <initlock>
  freerange(end, (void*)PHYSTOP);
    80000ae6:	45c5                	li	a1,17
    80000ae8:	05ee                	slli	a1,a1,0x1b
    80000aea:	00023517          	auipc	a0,0x23
    80000aee:	4ee50513          	addi	a0,a0,1262 # 80023fd8 <end>
    80000af2:	f91ff0ef          	jal	80000a82 <freerange>
}
    80000af6:	60a2                	ld	ra,8(sp)
    80000af8:	6402                	ld	s0,0(sp)
    80000afa:	0141                	addi	sp,sp,16
    80000afc:	8082                	ret

0000000080000afe <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000afe:	1101                	addi	sp,sp,-32
    80000b00:	ec06                	sd	ra,24(sp)
    80000b02:	e822                	sd	s0,16(sp)
    80000b04:	e426                	sd	s1,8(sp)
    80000b06:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b08:	00012497          	auipc	s1,0x12
    80000b0c:	88048493          	addi	s1,s1,-1920 # 80012388 <kmem>
    80000b10:	8526                	mv	a0,s1
    80000b12:	0bc000ef          	jal	80000bce <acquire>
  r = kmem.freelist;
    80000b16:	6c84                	ld	s1,24(s1)
  if(r)
    80000b18:	c485                	beqz	s1,80000b40 <kalloc+0x42>
    kmem.freelist = r->next;
    80000b1a:	609c                	ld	a5,0(s1)
    80000b1c:	00012517          	auipc	a0,0x12
    80000b20:	86c50513          	addi	a0,a0,-1940 # 80012388 <kmem>
    80000b24:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000b26:	140000ef          	jal	80000c66 <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000b2a:	6605                	lui	a2,0x1
    80000b2c:	4595                	li	a1,5
    80000b2e:	8526                	mv	a0,s1
    80000b30:	172000ef          	jal	80000ca2 <memset>
  return (void*)r;
}
    80000b34:	8526                	mv	a0,s1
    80000b36:	60e2                	ld	ra,24(sp)
    80000b38:	6442                	ld	s0,16(sp)
    80000b3a:	64a2                	ld	s1,8(sp)
    80000b3c:	6105                	addi	sp,sp,32
    80000b3e:	8082                	ret
  release(&kmem.lock);
    80000b40:	00012517          	auipc	a0,0x12
    80000b44:	84850513          	addi	a0,a0,-1976 # 80012388 <kmem>
    80000b48:	11e000ef          	jal	80000c66 <release>
  if(r)
    80000b4c:	b7e5                	j	80000b34 <kalloc+0x36>

0000000080000b4e <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000b4e:	1141                	addi	sp,sp,-16
    80000b50:	e422                	sd	s0,8(sp)
    80000b52:	0800                	addi	s0,sp,16
  lk->name = name;
    80000b54:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000b56:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000b5a:	00053823          	sd	zero,16(a0)
}
    80000b5e:	6422                	ld	s0,8(sp)
    80000b60:	0141                	addi	sp,sp,16
    80000b62:	8082                	ret

0000000080000b64 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000b64:	411c                	lw	a5,0(a0)
    80000b66:	e399                	bnez	a5,80000b6c <holding+0x8>
    80000b68:	4501                	li	a0,0
  return r;
}
    80000b6a:	8082                	ret
{
    80000b6c:	1101                	addi	sp,sp,-32
    80000b6e:	ec06                	sd	ra,24(sp)
    80000b70:	e822                	sd	s0,16(sp)
    80000b72:	e426                	sd	s1,8(sp)
    80000b74:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000b76:	6904                	ld	s1,16(a0)
    80000b78:	53b000ef          	jal	800018b2 <mycpu>
    80000b7c:	40a48533          	sub	a0,s1,a0
    80000b80:	00153513          	seqz	a0,a0
}
    80000b84:	60e2                	ld	ra,24(sp)
    80000b86:	6442                	ld	s0,16(sp)
    80000b88:	64a2                	ld	s1,8(sp)
    80000b8a:	6105                	addi	sp,sp,32
    80000b8c:	8082                	ret

0000000080000b8e <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000b8e:	1101                	addi	sp,sp,-32
    80000b90:	ec06                	sd	ra,24(sp)
    80000b92:	e822                	sd	s0,16(sp)
    80000b94:	e426                	sd	s1,8(sp)
    80000b96:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000b98:	100024f3          	csrr	s1,sstatus
    80000b9c:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000ba0:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000ba2:	10079073          	csrw	sstatus,a5

  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  intr_off();

  if(mycpu()->noff == 0)
    80000ba6:	50d000ef          	jal	800018b2 <mycpu>
    80000baa:	5d3c                	lw	a5,120(a0)
    80000bac:	cb99                	beqz	a5,80000bc2 <push_off+0x34>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000bae:	505000ef          	jal	800018b2 <mycpu>
    80000bb2:	5d3c                	lw	a5,120(a0)
    80000bb4:	2785                	addiw	a5,a5,1
    80000bb6:	dd3c                	sw	a5,120(a0)
}
    80000bb8:	60e2                	ld	ra,24(sp)
    80000bba:	6442                	ld	s0,16(sp)
    80000bbc:	64a2                	ld	s1,8(sp)
    80000bbe:	6105                	addi	sp,sp,32
    80000bc0:	8082                	ret
    mycpu()->intena = old;
    80000bc2:	4f1000ef          	jal	800018b2 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000bc6:	8085                	srli	s1,s1,0x1
    80000bc8:	8885                	andi	s1,s1,1
    80000bca:	dd64                	sw	s1,124(a0)
    80000bcc:	b7cd                	j	80000bae <push_off+0x20>

0000000080000bce <acquire>:
{
    80000bce:	1101                	addi	sp,sp,-32
    80000bd0:	ec06                	sd	ra,24(sp)
    80000bd2:	e822                	sd	s0,16(sp)
    80000bd4:	e426                	sd	s1,8(sp)
    80000bd6:	1000                	addi	s0,sp,32
    80000bd8:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000bda:	fb5ff0ef          	jal	80000b8e <push_off>
  if(holding(lk))
    80000bde:	8526                	mv	a0,s1
    80000be0:	f85ff0ef          	jal	80000b64 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000be4:	4705                	li	a4,1
  if(holding(lk))
    80000be6:	e105                	bnez	a0,80000c06 <acquire+0x38>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000be8:	87ba                	mv	a5,a4
    80000bea:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000bee:	2781                	sext.w	a5,a5
    80000bf0:	ffe5                	bnez	a5,80000be8 <acquire+0x1a>
  __sync_synchronize();
    80000bf2:	0330000f          	fence	rw,rw
  lk->cpu = mycpu();
    80000bf6:	4bd000ef          	jal	800018b2 <mycpu>
    80000bfa:	e888                	sd	a0,16(s1)
}
    80000bfc:	60e2                	ld	ra,24(sp)
    80000bfe:	6442                	ld	s0,16(sp)
    80000c00:	64a2                	ld	s1,8(sp)
    80000c02:	6105                	addi	sp,sp,32
    80000c04:	8082                	ret
    panic("acquire");
    80000c06:	00006517          	auipc	a0,0x6
    80000c0a:	44250513          	addi	a0,a0,1090 # 80007048 <etext+0x48>
    80000c0e:	bd3ff0ef          	jal	800007e0 <panic>

0000000080000c12 <pop_off>:

void
pop_off(void)
{
    80000c12:	1141                	addi	sp,sp,-16
    80000c14:	e406                	sd	ra,8(sp)
    80000c16:	e022                	sd	s0,0(sp)
    80000c18:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c1a:	499000ef          	jal	800018b2 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c1e:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c22:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000c24:	e78d                	bnez	a5,80000c4e <pop_off+0x3c>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000c26:	5d3c                	lw	a5,120(a0)
    80000c28:	02f05963          	blez	a5,80000c5a <pop_off+0x48>
    panic("pop_off");
  c->noff -= 1;
    80000c2c:	37fd                	addiw	a5,a5,-1
    80000c2e:	0007871b          	sext.w	a4,a5
    80000c32:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000c34:	eb09                	bnez	a4,80000c46 <pop_off+0x34>
    80000c36:	5d7c                	lw	a5,124(a0)
    80000c38:	c799                	beqz	a5,80000c46 <pop_off+0x34>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c3a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000c3e:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c42:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000c46:	60a2                	ld	ra,8(sp)
    80000c48:	6402                	ld	s0,0(sp)
    80000c4a:	0141                	addi	sp,sp,16
    80000c4c:	8082                	ret
    panic("pop_off - interruptible");
    80000c4e:	00006517          	auipc	a0,0x6
    80000c52:	40250513          	addi	a0,a0,1026 # 80007050 <etext+0x50>
    80000c56:	b8bff0ef          	jal	800007e0 <panic>
    panic("pop_off");
    80000c5a:	00006517          	auipc	a0,0x6
    80000c5e:	40e50513          	addi	a0,a0,1038 # 80007068 <etext+0x68>
    80000c62:	b7fff0ef          	jal	800007e0 <panic>

0000000080000c66 <release>:
{
    80000c66:	1101                	addi	sp,sp,-32
    80000c68:	ec06                	sd	ra,24(sp)
    80000c6a:	e822                	sd	s0,16(sp)
    80000c6c:	e426                	sd	s1,8(sp)
    80000c6e:	1000                	addi	s0,sp,32
    80000c70:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000c72:	ef3ff0ef          	jal	80000b64 <holding>
    80000c76:	c105                	beqz	a0,80000c96 <release+0x30>
  lk->cpu = 0;
    80000c78:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000c7c:	0330000f          	fence	rw,rw
  __sync_lock_release(&lk->locked);
    80000c80:	0310000f          	fence	rw,w
    80000c84:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000c88:	f8bff0ef          	jal	80000c12 <pop_off>
}
    80000c8c:	60e2                	ld	ra,24(sp)
    80000c8e:	6442                	ld	s0,16(sp)
    80000c90:	64a2                	ld	s1,8(sp)
    80000c92:	6105                	addi	sp,sp,32
    80000c94:	8082                	ret
    panic("release");
    80000c96:	00006517          	auipc	a0,0x6
    80000c9a:	3da50513          	addi	a0,a0,986 # 80007070 <etext+0x70>
    80000c9e:	b43ff0ef          	jal	800007e0 <panic>

0000000080000ca2 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000ca2:	1141                	addi	sp,sp,-16
    80000ca4:	e422                	sd	s0,8(sp)
    80000ca6:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000ca8:	ca19                	beqz	a2,80000cbe <memset+0x1c>
    80000caa:	87aa                	mv	a5,a0
    80000cac:	1602                	slli	a2,a2,0x20
    80000cae:	9201                	srli	a2,a2,0x20
    80000cb0:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000cb4:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000cb8:	0785                	addi	a5,a5,1
    80000cba:	fee79de3          	bne	a5,a4,80000cb4 <memset+0x12>
  }
  return dst;
}
    80000cbe:	6422                	ld	s0,8(sp)
    80000cc0:	0141                	addi	sp,sp,16
    80000cc2:	8082                	ret

0000000080000cc4 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000cc4:	1141                	addi	sp,sp,-16
    80000cc6:	e422                	sd	s0,8(sp)
    80000cc8:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000cca:	ca05                	beqz	a2,80000cfa <memcmp+0x36>
    80000ccc:	fff6069b          	addiw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000cd0:	1682                	slli	a3,a3,0x20
    80000cd2:	9281                	srli	a3,a3,0x20
    80000cd4:	0685                	addi	a3,a3,1
    80000cd6:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000cd8:	00054783          	lbu	a5,0(a0)
    80000cdc:	0005c703          	lbu	a4,0(a1)
    80000ce0:	00e79863          	bne	a5,a4,80000cf0 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000ce4:	0505                	addi	a0,a0,1
    80000ce6:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000ce8:	fed518e3          	bne	a0,a3,80000cd8 <memcmp+0x14>
  }

  return 0;
    80000cec:	4501                	li	a0,0
    80000cee:	a019                	j	80000cf4 <memcmp+0x30>
      return *s1 - *s2;
    80000cf0:	40e7853b          	subw	a0,a5,a4
}
    80000cf4:	6422                	ld	s0,8(sp)
    80000cf6:	0141                	addi	sp,sp,16
    80000cf8:	8082                	ret
  return 0;
    80000cfa:	4501                	li	a0,0
    80000cfc:	bfe5                	j	80000cf4 <memcmp+0x30>

0000000080000cfe <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000cfe:	1141                	addi	sp,sp,-16
    80000d00:	e422                	sd	s0,8(sp)
    80000d02:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000d04:	c205                	beqz	a2,80000d24 <memmove+0x26>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000d06:	02a5e263          	bltu	a1,a0,80000d2a <memmove+0x2c>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000d0a:	1602                	slli	a2,a2,0x20
    80000d0c:	9201                	srli	a2,a2,0x20
    80000d0e:	00c587b3          	add	a5,a1,a2
{
    80000d12:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d14:	0585                	addi	a1,a1,1
    80000d16:	0705                	addi	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffdb029>
    80000d18:	fff5c683          	lbu	a3,-1(a1)
    80000d1c:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000d20:	feb79ae3          	bne	a5,a1,80000d14 <memmove+0x16>

  return dst;
}
    80000d24:	6422                	ld	s0,8(sp)
    80000d26:	0141                	addi	sp,sp,16
    80000d28:	8082                	ret
  if(s < d && s + n > d){
    80000d2a:	02061693          	slli	a3,a2,0x20
    80000d2e:	9281                	srli	a3,a3,0x20
    80000d30:	00d58733          	add	a4,a1,a3
    80000d34:	fce57be3          	bgeu	a0,a4,80000d0a <memmove+0xc>
    d += n;
    80000d38:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000d3a:	fff6079b          	addiw	a5,a2,-1
    80000d3e:	1782                	slli	a5,a5,0x20
    80000d40:	9381                	srli	a5,a5,0x20
    80000d42:	fff7c793          	not	a5,a5
    80000d46:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000d48:	177d                	addi	a4,a4,-1
    80000d4a:	16fd                	addi	a3,a3,-1
    80000d4c:	00074603          	lbu	a2,0(a4)
    80000d50:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000d54:	fef71ae3          	bne	a4,a5,80000d48 <memmove+0x4a>
    80000d58:	b7f1                	j	80000d24 <memmove+0x26>

0000000080000d5a <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000d5a:	1141                	addi	sp,sp,-16
    80000d5c:	e406                	sd	ra,8(sp)
    80000d5e:	e022                	sd	s0,0(sp)
    80000d60:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000d62:	f9dff0ef          	jal	80000cfe <memmove>
}
    80000d66:	60a2                	ld	ra,8(sp)
    80000d68:	6402                	ld	s0,0(sp)
    80000d6a:	0141                	addi	sp,sp,16
    80000d6c:	8082                	ret

0000000080000d6e <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000d6e:	1141                	addi	sp,sp,-16
    80000d70:	e422                	sd	s0,8(sp)
    80000d72:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000d74:	ce11                	beqz	a2,80000d90 <strncmp+0x22>
    80000d76:	00054783          	lbu	a5,0(a0)
    80000d7a:	cf89                	beqz	a5,80000d94 <strncmp+0x26>
    80000d7c:	0005c703          	lbu	a4,0(a1)
    80000d80:	00f71a63          	bne	a4,a5,80000d94 <strncmp+0x26>
    n--, p++, q++;
    80000d84:	367d                	addiw	a2,a2,-1
    80000d86:	0505                	addi	a0,a0,1
    80000d88:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000d8a:	f675                	bnez	a2,80000d76 <strncmp+0x8>
  if(n == 0)
    return 0;
    80000d8c:	4501                	li	a0,0
    80000d8e:	a801                	j	80000d9e <strncmp+0x30>
    80000d90:	4501                	li	a0,0
    80000d92:	a031                	j	80000d9e <strncmp+0x30>
  return (uchar)*p - (uchar)*q;
    80000d94:	00054503          	lbu	a0,0(a0)
    80000d98:	0005c783          	lbu	a5,0(a1)
    80000d9c:	9d1d                	subw	a0,a0,a5
}
    80000d9e:	6422                	ld	s0,8(sp)
    80000da0:	0141                	addi	sp,sp,16
    80000da2:	8082                	ret

0000000080000da4 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000da4:	1141                	addi	sp,sp,-16
    80000da6:	e422                	sd	s0,8(sp)
    80000da8:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000daa:	87aa                	mv	a5,a0
    80000dac:	86b2                	mv	a3,a2
    80000dae:	367d                	addiw	a2,a2,-1
    80000db0:	02d05563          	blez	a3,80000dda <strncpy+0x36>
    80000db4:	0785                	addi	a5,a5,1
    80000db6:	0005c703          	lbu	a4,0(a1)
    80000dba:	fee78fa3          	sb	a4,-1(a5)
    80000dbe:	0585                	addi	a1,a1,1
    80000dc0:	f775                	bnez	a4,80000dac <strncpy+0x8>
    ;
  while(n-- > 0)
    80000dc2:	873e                	mv	a4,a5
    80000dc4:	9fb5                	addw	a5,a5,a3
    80000dc6:	37fd                	addiw	a5,a5,-1
    80000dc8:	00c05963          	blez	a2,80000dda <strncpy+0x36>
    *s++ = 0;
    80000dcc:	0705                	addi	a4,a4,1
    80000dce:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000dd2:	40e786bb          	subw	a3,a5,a4
    80000dd6:	fed04be3          	bgtz	a3,80000dcc <strncpy+0x28>
  return os;
}
    80000dda:	6422                	ld	s0,8(sp)
    80000ddc:	0141                	addi	sp,sp,16
    80000dde:	8082                	ret

0000000080000de0 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000de0:	1141                	addi	sp,sp,-16
    80000de2:	e422                	sd	s0,8(sp)
    80000de4:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000de6:	02c05363          	blez	a2,80000e0c <safestrcpy+0x2c>
    80000dea:	fff6069b          	addiw	a3,a2,-1
    80000dee:	1682                	slli	a3,a3,0x20
    80000df0:	9281                	srli	a3,a3,0x20
    80000df2:	96ae                	add	a3,a3,a1
    80000df4:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000df6:	00d58963          	beq	a1,a3,80000e08 <safestrcpy+0x28>
    80000dfa:	0585                	addi	a1,a1,1
    80000dfc:	0785                	addi	a5,a5,1
    80000dfe:	fff5c703          	lbu	a4,-1(a1)
    80000e02:	fee78fa3          	sb	a4,-1(a5)
    80000e06:	fb65                	bnez	a4,80000df6 <safestrcpy+0x16>
    ;
  *s = 0;
    80000e08:	00078023          	sb	zero,0(a5)
  return os;
}
    80000e0c:	6422                	ld	s0,8(sp)
    80000e0e:	0141                	addi	sp,sp,16
    80000e10:	8082                	ret

0000000080000e12 <strlen>:

int
strlen(const char *s)
{
    80000e12:	1141                	addi	sp,sp,-16
    80000e14:	e422                	sd	s0,8(sp)
    80000e16:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000e18:	00054783          	lbu	a5,0(a0)
    80000e1c:	cf91                	beqz	a5,80000e38 <strlen+0x26>
    80000e1e:	0505                	addi	a0,a0,1
    80000e20:	87aa                	mv	a5,a0
    80000e22:	86be                	mv	a3,a5
    80000e24:	0785                	addi	a5,a5,1
    80000e26:	fff7c703          	lbu	a4,-1(a5)
    80000e2a:	ff65                	bnez	a4,80000e22 <strlen+0x10>
    80000e2c:	40a6853b          	subw	a0,a3,a0
    80000e30:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    80000e32:	6422                	ld	s0,8(sp)
    80000e34:	0141                	addi	sp,sp,16
    80000e36:	8082                	ret
  for(n = 0; s[n]; n++)
    80000e38:	4501                	li	a0,0
    80000e3a:	bfe5                	j	80000e32 <strlen+0x20>

0000000080000e3c <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000e3c:	1141                	addi	sp,sp,-16
    80000e3e:	e406                	sd	ra,8(sp)
    80000e40:	e022                	sd	s0,0(sp)
    80000e42:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80000e44:	25f000ef          	jal	800018a2 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000e48:	00009717          	auipc	a4,0x9
    80000e4c:	44870713          	addi	a4,a4,1096 # 8000a290 <started>
  if(cpuid() == 0){
    80000e50:	c51d                	beqz	a0,80000e7e <main+0x42>
    while(started == 0)
    80000e52:	431c                	lw	a5,0(a4)
    80000e54:	2781                	sext.w	a5,a5
    80000e56:	dff5                	beqz	a5,80000e52 <main+0x16>
      ;
    __sync_synchronize();
    80000e58:	0330000f          	fence	rw,rw
    printf("hart %d starting\n", cpuid());
    80000e5c:	247000ef          	jal	800018a2 <cpuid>
    80000e60:	85aa                	mv	a1,a0
    80000e62:	00006517          	auipc	a0,0x6
    80000e66:	23650513          	addi	a0,a0,566 # 80007098 <etext+0x98>
    80000e6a:	e90ff0ef          	jal	800004fa <printf>
    kvminithart();    // turn on paging
    80000e6e:	080000ef          	jal	80000eee <kvminithart>
    trapinithart();   // install kernel trap vector
    80000e72:	6f8010ef          	jal	8000256a <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000e76:	772040ef          	jal	800055e8 <plicinithart>
  }

  scheduler();        
    80000e7a:	7a5000ef          	jal	80001e1e <scheduler>
    consoleinit();
    80000e7e:	da6ff0ef          	jal	80000424 <consoleinit>
    printfinit();
    80000e82:	99bff0ef          	jal	8000081c <printfinit>
    printf("\n");
    80000e86:	00006517          	auipc	a0,0x6
    80000e8a:	1f250513          	addi	a0,a0,498 # 80007078 <etext+0x78>
    80000e8e:	e6cff0ef          	jal	800004fa <printf>
    printf("xv6 kernel is booting\n");
    80000e92:	00006517          	auipc	a0,0x6
    80000e96:	1ee50513          	addi	a0,a0,494 # 80007080 <etext+0x80>
    80000e9a:	e60ff0ef          	jal	800004fa <printf>
    printf("\n");
    80000e9e:	00006517          	auipc	a0,0x6
    80000ea2:	1da50513          	addi	a0,a0,474 # 80007078 <etext+0x78>
    80000ea6:	e54ff0ef          	jal	800004fa <printf>
    kinit();         // physical page allocator
    80000eaa:	c21ff0ef          	jal	80000aca <kinit>
    kvminit();       // create kernel page table
    80000eae:	2ca000ef          	jal	80001178 <kvminit>
    kvminithart();   // turn on paging
    80000eb2:	03c000ef          	jal	80000eee <kvminithart>
    procinit();      // process table
    80000eb6:	137000ef          	jal	800017ec <procinit>
    trapinit();      // trap vectors
    80000eba:	68c010ef          	jal	80002546 <trapinit>
    trapinithart();  // install kernel trap vector
    80000ebe:	6ac010ef          	jal	8000256a <trapinithart>
    plicinit();      // set up interrupt controller
    80000ec2:	70c040ef          	jal	800055ce <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000ec6:	722040ef          	jal	800055e8 <plicinithart>
    binit();         // buffer cache
    80000eca:	5b7010ef          	jal	80002c80 <binit>
    iinit();         // inode table
    80000ece:	33c020ef          	jal	8000320a <iinit>
    fileinit();      // file table
    80000ed2:	22e030ef          	jal	80004100 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000ed6:	003040ef          	jal	800056d8 <virtio_disk_init>
    userinit();      // first user process
    80000eda:	5ab000ef          	jal	80001c84 <userinit>
    __sync_synchronize();
    80000ede:	0330000f          	fence	rw,rw
    started = 1;
    80000ee2:	4785                	li	a5,1
    80000ee4:	00009717          	auipc	a4,0x9
    80000ee8:	3af72623          	sw	a5,940(a4) # 8000a290 <started>
    80000eec:	b779                	j	80000e7a <main+0x3e>

0000000080000eee <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000eee:	1141                	addi	sp,sp,-16
    80000ef0:	e422                	sd	s0,8(sp)
    80000ef2:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000ef4:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000ef8:	00009797          	auipc	a5,0x9
    80000efc:	3a07b783          	ld	a5,928(a5) # 8000a298 <kernel_pagetable>
    80000f00:	83b1                	srli	a5,a5,0xc
    80000f02:	577d                	li	a4,-1
    80000f04:	177e                	slli	a4,a4,0x3f
    80000f06:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80000f08:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80000f0c:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000f10:	6422                	ld	s0,8(sp)
    80000f12:	0141                	addi	sp,sp,16
    80000f14:	8082                	ret

0000000080000f16 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000f16:	7139                	addi	sp,sp,-64
    80000f18:	fc06                	sd	ra,56(sp)
    80000f1a:	f822                	sd	s0,48(sp)
    80000f1c:	f426                	sd	s1,40(sp)
    80000f1e:	f04a                	sd	s2,32(sp)
    80000f20:	ec4e                	sd	s3,24(sp)
    80000f22:	e852                	sd	s4,16(sp)
    80000f24:	e456                	sd	s5,8(sp)
    80000f26:	e05a                	sd	s6,0(sp)
    80000f28:	0080                	addi	s0,sp,64
    80000f2a:	84aa                	mv	s1,a0
    80000f2c:	89ae                	mv	s3,a1
    80000f2e:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    80000f30:	57fd                	li	a5,-1
    80000f32:	83e9                	srli	a5,a5,0x1a
    80000f34:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80000f36:	4b31                	li	s6,12
  if(va >= MAXVA)
    80000f38:	02b7fc63          	bgeu	a5,a1,80000f70 <walk+0x5a>
    panic("walk");
    80000f3c:	00006517          	auipc	a0,0x6
    80000f40:	17450513          	addi	a0,a0,372 # 800070b0 <etext+0xb0>
    80000f44:	89dff0ef          	jal	800007e0 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80000f48:	060a8263          	beqz	s5,80000fac <walk+0x96>
    80000f4c:	bb3ff0ef          	jal	80000afe <kalloc>
    80000f50:	84aa                	mv	s1,a0
    80000f52:	c139                	beqz	a0,80000f98 <walk+0x82>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80000f54:	6605                	lui	a2,0x1
    80000f56:	4581                	li	a1,0
    80000f58:	d4bff0ef          	jal	80000ca2 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80000f5c:	00c4d793          	srli	a5,s1,0xc
    80000f60:	07aa                	slli	a5,a5,0xa
    80000f62:	0017e793          	ori	a5,a5,1
    80000f66:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    80000f6a:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffdb01f>
    80000f6c:	036a0063          	beq	s4,s6,80000f8c <walk+0x76>
    pte_t *pte = &pagetable[PX(level, va)];
    80000f70:	0149d933          	srl	s2,s3,s4
    80000f74:	1ff97913          	andi	s2,s2,511
    80000f78:	090e                	slli	s2,s2,0x3
    80000f7a:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80000f7c:	00093483          	ld	s1,0(s2)
    80000f80:	0014f793          	andi	a5,s1,1
    80000f84:	d3f1                	beqz	a5,80000f48 <walk+0x32>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000f86:	80a9                	srli	s1,s1,0xa
    80000f88:	04b2                	slli	s1,s1,0xc
    80000f8a:	b7c5                	j	80000f6a <walk+0x54>
    }
  }
  return &pagetable[PX(0, va)];
    80000f8c:	00c9d513          	srli	a0,s3,0xc
    80000f90:	1ff57513          	andi	a0,a0,511
    80000f94:	050e                	slli	a0,a0,0x3
    80000f96:	9526                	add	a0,a0,s1
}
    80000f98:	70e2                	ld	ra,56(sp)
    80000f9a:	7442                	ld	s0,48(sp)
    80000f9c:	74a2                	ld	s1,40(sp)
    80000f9e:	7902                	ld	s2,32(sp)
    80000fa0:	69e2                	ld	s3,24(sp)
    80000fa2:	6a42                	ld	s4,16(sp)
    80000fa4:	6aa2                	ld	s5,8(sp)
    80000fa6:	6b02                	ld	s6,0(sp)
    80000fa8:	6121                	addi	sp,sp,64
    80000faa:	8082                	ret
        return 0;
    80000fac:	4501                	li	a0,0
    80000fae:	b7ed                	j	80000f98 <walk+0x82>

0000000080000fb0 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    80000fb0:	57fd                	li	a5,-1
    80000fb2:	83e9                	srli	a5,a5,0x1a
    80000fb4:	00b7f463          	bgeu	a5,a1,80000fbc <walkaddr+0xc>
    return 0;
    80000fb8:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80000fba:	8082                	ret
{
    80000fbc:	1141                	addi	sp,sp,-16
    80000fbe:	e406                	sd	ra,8(sp)
    80000fc0:	e022                	sd	s0,0(sp)
    80000fc2:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80000fc4:	4601                	li	a2,0
    80000fc6:	f51ff0ef          	jal	80000f16 <walk>
  if(pte == 0)
    80000fca:	c105                	beqz	a0,80000fea <walkaddr+0x3a>
  if((*pte & PTE_V) == 0)
    80000fcc:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    80000fce:	0117f693          	andi	a3,a5,17
    80000fd2:	4745                	li	a4,17
    return 0;
    80000fd4:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    80000fd6:	00e68663          	beq	a3,a4,80000fe2 <walkaddr+0x32>
}
    80000fda:	60a2                	ld	ra,8(sp)
    80000fdc:	6402                	ld	s0,0(sp)
    80000fde:	0141                	addi	sp,sp,16
    80000fe0:	8082                	ret
  pa = PTE2PA(*pte);
    80000fe2:	83a9                	srli	a5,a5,0xa
    80000fe4:	00c79513          	slli	a0,a5,0xc
  return pa;
    80000fe8:	bfcd                	j	80000fda <walkaddr+0x2a>
    return 0;
    80000fea:	4501                	li	a0,0
    80000fec:	b7fd                	j	80000fda <walkaddr+0x2a>

0000000080000fee <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80000fee:	715d                	addi	sp,sp,-80
    80000ff0:	e486                	sd	ra,72(sp)
    80000ff2:	e0a2                	sd	s0,64(sp)
    80000ff4:	fc26                	sd	s1,56(sp)
    80000ff6:	f84a                	sd	s2,48(sp)
    80000ff8:	f44e                	sd	s3,40(sp)
    80000ffa:	f052                	sd	s4,32(sp)
    80000ffc:	ec56                	sd	s5,24(sp)
    80000ffe:	e85a                	sd	s6,16(sp)
    80001000:	e45e                	sd	s7,8(sp)
    80001002:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80001004:	03459793          	slli	a5,a1,0x34
    80001008:	e7a9                	bnez	a5,80001052 <mappages+0x64>
    8000100a:	8aaa                	mv	s5,a0
    8000100c:	8b3a                	mv	s6,a4
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    8000100e:	03461793          	slli	a5,a2,0x34
    80001012:	e7b1                	bnez	a5,8000105e <mappages+0x70>
    panic("mappages: size not aligned");

  if(size == 0)
    80001014:	ca39                	beqz	a2,8000106a <mappages+0x7c>
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
    80001016:	77fd                	lui	a5,0xfffff
    80001018:	963e                	add	a2,a2,a5
    8000101a:	00b609b3          	add	s3,a2,a1
  a = va;
    8000101e:	892e                	mv	s2,a1
    80001020:	40b68a33          	sub	s4,a3,a1
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    80001024:	6b85                	lui	s7,0x1
    80001026:	014904b3          	add	s1,s2,s4
    if((pte = walk(pagetable, a, 1)) == 0)
    8000102a:	4605                	li	a2,1
    8000102c:	85ca                	mv	a1,s2
    8000102e:	8556                	mv	a0,s5
    80001030:	ee7ff0ef          	jal	80000f16 <walk>
    80001034:	c539                	beqz	a0,80001082 <mappages+0x94>
    if(*pte & PTE_V)
    80001036:	611c                	ld	a5,0(a0)
    80001038:	8b85                	andi	a5,a5,1
    8000103a:	ef95                	bnez	a5,80001076 <mappages+0x88>
    *pte = PA2PTE(pa) | perm | PTE_V;
    8000103c:	80b1                	srli	s1,s1,0xc
    8000103e:	04aa                	slli	s1,s1,0xa
    80001040:	0164e4b3          	or	s1,s1,s6
    80001044:	0014e493          	ori	s1,s1,1
    80001048:	e104                	sd	s1,0(a0)
    if(a == last)
    8000104a:	05390863          	beq	s2,s3,8000109a <mappages+0xac>
    a += PGSIZE;
    8000104e:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    80001050:	bfd9                	j	80001026 <mappages+0x38>
    panic("mappages: va not aligned");
    80001052:	00006517          	auipc	a0,0x6
    80001056:	06650513          	addi	a0,a0,102 # 800070b8 <etext+0xb8>
    8000105a:	f86ff0ef          	jal	800007e0 <panic>
    panic("mappages: size not aligned");
    8000105e:	00006517          	auipc	a0,0x6
    80001062:	07a50513          	addi	a0,a0,122 # 800070d8 <etext+0xd8>
    80001066:	f7aff0ef          	jal	800007e0 <panic>
    panic("mappages: size");
    8000106a:	00006517          	auipc	a0,0x6
    8000106e:	08e50513          	addi	a0,a0,142 # 800070f8 <etext+0xf8>
    80001072:	f6eff0ef          	jal	800007e0 <panic>
      panic("mappages: remap");
    80001076:	00006517          	auipc	a0,0x6
    8000107a:	09250513          	addi	a0,a0,146 # 80007108 <etext+0x108>
    8000107e:	f62ff0ef          	jal	800007e0 <panic>
      return -1;
    80001082:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001084:	60a6                	ld	ra,72(sp)
    80001086:	6406                	ld	s0,64(sp)
    80001088:	74e2                	ld	s1,56(sp)
    8000108a:	7942                	ld	s2,48(sp)
    8000108c:	79a2                	ld	s3,40(sp)
    8000108e:	7a02                	ld	s4,32(sp)
    80001090:	6ae2                	ld	s5,24(sp)
    80001092:	6b42                	ld	s6,16(sp)
    80001094:	6ba2                	ld	s7,8(sp)
    80001096:	6161                	addi	sp,sp,80
    80001098:	8082                	ret
  return 0;
    8000109a:	4501                	li	a0,0
    8000109c:	b7e5                	j	80001084 <mappages+0x96>

000000008000109e <kvmmap>:
{
    8000109e:	1141                	addi	sp,sp,-16
    800010a0:	e406                	sd	ra,8(sp)
    800010a2:	e022                	sd	s0,0(sp)
    800010a4:	0800                	addi	s0,sp,16
    800010a6:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    800010a8:	86b2                	mv	a3,a2
    800010aa:	863e                	mv	a2,a5
    800010ac:	f43ff0ef          	jal	80000fee <mappages>
    800010b0:	e509                	bnez	a0,800010ba <kvmmap+0x1c>
}
    800010b2:	60a2                	ld	ra,8(sp)
    800010b4:	6402                	ld	s0,0(sp)
    800010b6:	0141                	addi	sp,sp,16
    800010b8:	8082                	ret
    panic("kvmmap");
    800010ba:	00006517          	auipc	a0,0x6
    800010be:	05e50513          	addi	a0,a0,94 # 80007118 <etext+0x118>
    800010c2:	f1eff0ef          	jal	800007e0 <panic>

00000000800010c6 <kvmmake>:
{
    800010c6:	1101                	addi	sp,sp,-32
    800010c8:	ec06                	sd	ra,24(sp)
    800010ca:	e822                	sd	s0,16(sp)
    800010cc:	e426                	sd	s1,8(sp)
    800010ce:	e04a                	sd	s2,0(sp)
    800010d0:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    800010d2:	a2dff0ef          	jal	80000afe <kalloc>
    800010d6:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800010d8:	6605                	lui	a2,0x1
    800010da:	4581                	li	a1,0
    800010dc:	bc7ff0ef          	jal	80000ca2 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800010e0:	4719                	li	a4,6
    800010e2:	6685                	lui	a3,0x1
    800010e4:	10000637          	lui	a2,0x10000
    800010e8:	100005b7          	lui	a1,0x10000
    800010ec:	8526                	mv	a0,s1
    800010ee:	fb1ff0ef          	jal	8000109e <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800010f2:	4719                	li	a4,6
    800010f4:	6685                	lui	a3,0x1
    800010f6:	10001637          	lui	a2,0x10001
    800010fa:	100015b7          	lui	a1,0x10001
    800010fe:	8526                	mv	a0,s1
    80001100:	f9fff0ef          	jal	8000109e <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    80001104:	4719                	li	a4,6
    80001106:	040006b7          	lui	a3,0x4000
    8000110a:	0c000637          	lui	a2,0xc000
    8000110e:	0c0005b7          	lui	a1,0xc000
    80001112:	8526                	mv	a0,s1
    80001114:	f8bff0ef          	jal	8000109e <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    80001118:	00006917          	auipc	s2,0x6
    8000111c:	ee890913          	addi	s2,s2,-280 # 80007000 <etext>
    80001120:	4729                	li	a4,10
    80001122:	80006697          	auipc	a3,0x80006
    80001126:	ede68693          	addi	a3,a3,-290 # 7000 <_entry-0x7fff9000>
    8000112a:	4605                	li	a2,1
    8000112c:	067e                	slli	a2,a2,0x1f
    8000112e:	85b2                	mv	a1,a2
    80001130:	8526                	mv	a0,s1
    80001132:	f6dff0ef          	jal	8000109e <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    80001136:	46c5                	li	a3,17
    80001138:	06ee                	slli	a3,a3,0x1b
    8000113a:	4719                	li	a4,6
    8000113c:	412686b3          	sub	a3,a3,s2
    80001140:	864a                	mv	a2,s2
    80001142:	85ca                	mv	a1,s2
    80001144:	8526                	mv	a0,s1
    80001146:	f59ff0ef          	jal	8000109e <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    8000114a:	4729                	li	a4,10
    8000114c:	6685                	lui	a3,0x1
    8000114e:	00005617          	auipc	a2,0x5
    80001152:	eb260613          	addi	a2,a2,-334 # 80006000 <_trampoline>
    80001156:	040005b7          	lui	a1,0x4000
    8000115a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    8000115c:	05b2                	slli	a1,a1,0xc
    8000115e:	8526                	mv	a0,s1
    80001160:	f3fff0ef          	jal	8000109e <kvmmap>
  proc_mapstacks(kpgtbl);
    80001164:	8526                	mv	a0,s1
    80001166:	5ee000ef          	jal	80001754 <proc_mapstacks>
}
    8000116a:	8526                	mv	a0,s1
    8000116c:	60e2                	ld	ra,24(sp)
    8000116e:	6442                	ld	s0,16(sp)
    80001170:	64a2                	ld	s1,8(sp)
    80001172:	6902                	ld	s2,0(sp)
    80001174:	6105                	addi	sp,sp,32
    80001176:	8082                	ret

0000000080001178 <kvminit>:
{
    80001178:	1141                	addi	sp,sp,-16
    8000117a:	e406                	sd	ra,8(sp)
    8000117c:	e022                	sd	s0,0(sp)
    8000117e:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    80001180:	f47ff0ef          	jal	800010c6 <kvmmake>
    80001184:	00009797          	auipc	a5,0x9
    80001188:	10a7ba23          	sd	a0,276(a5) # 8000a298 <kernel_pagetable>
}
    8000118c:	60a2                	ld	ra,8(sp)
    8000118e:	6402                	ld	s0,0(sp)
    80001190:	0141                	addi	sp,sp,16
    80001192:	8082                	ret

0000000080001194 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001194:	1101                	addi	sp,sp,-32
    80001196:	ec06                	sd	ra,24(sp)
    80001198:	e822                	sd	s0,16(sp)
    8000119a:	e426                	sd	s1,8(sp)
    8000119c:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    8000119e:	961ff0ef          	jal	80000afe <kalloc>
    800011a2:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800011a4:	c509                	beqz	a0,800011ae <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    800011a6:	6605                	lui	a2,0x1
    800011a8:	4581                	li	a1,0
    800011aa:	af9ff0ef          	jal	80000ca2 <memset>
  return pagetable;
}
    800011ae:	8526                	mv	a0,s1
    800011b0:	60e2                	ld	ra,24(sp)
    800011b2:	6442                	ld	s0,16(sp)
    800011b4:	64a2                	ld	s1,8(sp)
    800011b6:	6105                	addi	sp,sp,32
    800011b8:	8082                	ret

00000000800011ba <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800011ba:	7139                	addi	sp,sp,-64
    800011bc:	fc06                	sd	ra,56(sp)
    800011be:	f822                	sd	s0,48(sp)
    800011c0:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    800011c2:	03459793          	slli	a5,a1,0x34
    800011c6:	e38d                	bnez	a5,800011e8 <uvmunmap+0x2e>
    800011c8:	f04a                	sd	s2,32(sp)
    800011ca:	ec4e                	sd	s3,24(sp)
    800011cc:	e852                	sd	s4,16(sp)
    800011ce:	e456                	sd	s5,8(sp)
    800011d0:	e05a                	sd	s6,0(sp)
    800011d2:	8a2a                	mv	s4,a0
    800011d4:	892e                	mv	s2,a1
    800011d6:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800011d8:	0632                	slli	a2,a2,0xc
    800011da:	00b609b3          	add	s3,a2,a1
    800011de:	6b05                	lui	s6,0x1
    800011e0:	0535f963          	bgeu	a1,s3,80001232 <uvmunmap+0x78>
    800011e4:	f426                	sd	s1,40(sp)
    800011e6:	a015                	j	8000120a <uvmunmap+0x50>
    800011e8:	f426                	sd	s1,40(sp)
    800011ea:	f04a                	sd	s2,32(sp)
    800011ec:	ec4e                	sd	s3,24(sp)
    800011ee:	e852                	sd	s4,16(sp)
    800011f0:	e456                	sd	s5,8(sp)
    800011f2:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    800011f4:	00006517          	auipc	a0,0x6
    800011f8:	f2c50513          	addi	a0,a0,-212 # 80007120 <etext+0x120>
    800011fc:	de4ff0ef          	jal	800007e0 <panic>
      continue;
    if(do_free){
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
    80001200:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001204:	995a                	add	s2,s2,s6
    80001206:	03397563          	bgeu	s2,s3,80001230 <uvmunmap+0x76>
    if((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    8000120a:	4601                	li	a2,0
    8000120c:	85ca                	mv	a1,s2
    8000120e:	8552                	mv	a0,s4
    80001210:	d07ff0ef          	jal	80000f16 <walk>
    80001214:	84aa                	mv	s1,a0
    80001216:	d57d                	beqz	a0,80001204 <uvmunmap+0x4a>
    if((*pte & PTE_V) == 0)  // has physical page been allocated?
    80001218:	611c                	ld	a5,0(a0)
    8000121a:	0017f713          	andi	a4,a5,1
    8000121e:	d37d                	beqz	a4,80001204 <uvmunmap+0x4a>
    if(do_free){
    80001220:	fe0a80e3          	beqz	s5,80001200 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    80001224:	83a9                	srli	a5,a5,0xa
      kfree((void*)pa);
    80001226:	00c79513          	slli	a0,a5,0xc
    8000122a:	ff2ff0ef          	jal	80000a1c <kfree>
    8000122e:	bfc9                	j	80001200 <uvmunmap+0x46>
    80001230:	74a2                	ld	s1,40(sp)
    80001232:	7902                	ld	s2,32(sp)
    80001234:	69e2                	ld	s3,24(sp)
    80001236:	6a42                	ld	s4,16(sp)
    80001238:	6aa2                	ld	s5,8(sp)
    8000123a:	6b02                	ld	s6,0(sp)
  }
}
    8000123c:	70e2                	ld	ra,56(sp)
    8000123e:	7442                	ld	s0,48(sp)
    80001240:	6121                	addi	sp,sp,64
    80001242:	8082                	ret

0000000080001244 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    80001244:	1101                	addi	sp,sp,-32
    80001246:	ec06                	sd	ra,24(sp)
    80001248:	e822                	sd	s0,16(sp)
    8000124a:	e426                	sd	s1,8(sp)
    8000124c:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    8000124e:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    80001250:	00b67d63          	bgeu	a2,a1,8000126a <uvmdealloc+0x26>
    80001254:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    80001256:	6785                	lui	a5,0x1
    80001258:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000125a:	00f60733          	add	a4,a2,a5
    8000125e:	76fd                	lui	a3,0xfffff
    80001260:	8f75                	and	a4,a4,a3
    80001262:	97ae                	add	a5,a5,a1
    80001264:	8ff5                	and	a5,a5,a3
    80001266:	00f76863          	bltu	a4,a5,80001276 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    8000126a:	8526                	mv	a0,s1
    8000126c:	60e2                	ld	ra,24(sp)
    8000126e:	6442                	ld	s0,16(sp)
    80001270:	64a2                	ld	s1,8(sp)
    80001272:	6105                	addi	sp,sp,32
    80001274:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80001276:	8f99                	sub	a5,a5,a4
    80001278:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    8000127a:	4685                	li	a3,1
    8000127c:	0007861b          	sext.w	a2,a5
    80001280:	85ba                	mv	a1,a4
    80001282:	f39ff0ef          	jal	800011ba <uvmunmap>
    80001286:	b7d5                	j	8000126a <uvmdealloc+0x26>

0000000080001288 <uvmalloc>:
  if(newsz < oldsz)
    80001288:	08b66f63          	bltu	a2,a1,80001326 <uvmalloc+0x9e>
{
    8000128c:	7139                	addi	sp,sp,-64
    8000128e:	fc06                	sd	ra,56(sp)
    80001290:	f822                	sd	s0,48(sp)
    80001292:	ec4e                	sd	s3,24(sp)
    80001294:	e852                	sd	s4,16(sp)
    80001296:	e456                	sd	s5,8(sp)
    80001298:	0080                	addi	s0,sp,64
    8000129a:	8aaa                	mv	s5,a0
    8000129c:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    8000129e:	6785                	lui	a5,0x1
    800012a0:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800012a2:	95be                	add	a1,a1,a5
    800012a4:	77fd                	lui	a5,0xfffff
    800012a6:	00f5f9b3          	and	s3,a1,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    800012aa:	08c9f063          	bgeu	s3,a2,8000132a <uvmalloc+0xa2>
    800012ae:	f426                	sd	s1,40(sp)
    800012b0:	f04a                	sd	s2,32(sp)
    800012b2:	e05a                	sd	s6,0(sp)
    800012b4:	894e                	mv	s2,s3
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    800012b6:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    800012ba:	845ff0ef          	jal	80000afe <kalloc>
    800012be:	84aa                	mv	s1,a0
    if(mem == 0){
    800012c0:	c515                	beqz	a0,800012ec <uvmalloc+0x64>
    memset(mem, 0, PGSIZE);
    800012c2:	6605                	lui	a2,0x1
    800012c4:	4581                	li	a1,0
    800012c6:	9ddff0ef          	jal	80000ca2 <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    800012ca:	875a                	mv	a4,s6
    800012cc:	86a6                	mv	a3,s1
    800012ce:	6605                	lui	a2,0x1
    800012d0:	85ca                	mv	a1,s2
    800012d2:	8556                	mv	a0,s5
    800012d4:	d1bff0ef          	jal	80000fee <mappages>
    800012d8:	e915                	bnez	a0,8000130c <uvmalloc+0x84>
  for(a = oldsz; a < newsz; a += PGSIZE){
    800012da:	6785                	lui	a5,0x1
    800012dc:	993e                	add	s2,s2,a5
    800012de:	fd496ee3          	bltu	s2,s4,800012ba <uvmalloc+0x32>
  return newsz;
    800012e2:	8552                	mv	a0,s4
    800012e4:	74a2                	ld	s1,40(sp)
    800012e6:	7902                	ld	s2,32(sp)
    800012e8:	6b02                	ld	s6,0(sp)
    800012ea:	a811                	j	800012fe <uvmalloc+0x76>
      uvmdealloc(pagetable, a, oldsz);
    800012ec:	864e                	mv	a2,s3
    800012ee:	85ca                	mv	a1,s2
    800012f0:	8556                	mv	a0,s5
    800012f2:	f53ff0ef          	jal	80001244 <uvmdealloc>
      return 0;
    800012f6:	4501                	li	a0,0
    800012f8:	74a2                	ld	s1,40(sp)
    800012fa:	7902                	ld	s2,32(sp)
    800012fc:	6b02                	ld	s6,0(sp)
}
    800012fe:	70e2                	ld	ra,56(sp)
    80001300:	7442                	ld	s0,48(sp)
    80001302:	69e2                	ld	s3,24(sp)
    80001304:	6a42                	ld	s4,16(sp)
    80001306:	6aa2                	ld	s5,8(sp)
    80001308:	6121                	addi	sp,sp,64
    8000130a:	8082                	ret
      kfree(mem);
    8000130c:	8526                	mv	a0,s1
    8000130e:	f0eff0ef          	jal	80000a1c <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001312:	864e                	mv	a2,s3
    80001314:	85ca                	mv	a1,s2
    80001316:	8556                	mv	a0,s5
    80001318:	f2dff0ef          	jal	80001244 <uvmdealloc>
      return 0;
    8000131c:	4501                	li	a0,0
    8000131e:	74a2                	ld	s1,40(sp)
    80001320:	7902                	ld	s2,32(sp)
    80001322:	6b02                	ld	s6,0(sp)
    80001324:	bfe9                	j	800012fe <uvmalloc+0x76>
    return oldsz;
    80001326:	852e                	mv	a0,a1
}
    80001328:	8082                	ret
  return newsz;
    8000132a:	8532                	mv	a0,a2
    8000132c:	bfc9                	j	800012fe <uvmalloc+0x76>

000000008000132e <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    8000132e:	7179                	addi	sp,sp,-48
    80001330:	f406                	sd	ra,40(sp)
    80001332:	f022                	sd	s0,32(sp)
    80001334:	ec26                	sd	s1,24(sp)
    80001336:	e84a                	sd	s2,16(sp)
    80001338:	e44e                	sd	s3,8(sp)
    8000133a:	e052                	sd	s4,0(sp)
    8000133c:	1800                	addi	s0,sp,48
    8000133e:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    80001340:	84aa                	mv	s1,a0
    80001342:	6905                	lui	s2,0x1
    80001344:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80001346:	4985                	li	s3,1
    80001348:	a819                	j	8000135e <freewalk+0x30>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    8000134a:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    8000134c:	00c79513          	slli	a0,a5,0xc
    80001350:	fdfff0ef          	jal	8000132e <freewalk>
      pagetable[i] = 0;
    80001354:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    80001358:	04a1                	addi	s1,s1,8
    8000135a:	01248f63          	beq	s1,s2,80001378 <freewalk+0x4a>
    pte_t pte = pagetable[i];
    8000135e:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80001360:	00f7f713          	andi	a4,a5,15
    80001364:	ff3703e3          	beq	a4,s3,8000134a <freewalk+0x1c>
    } else if(pte & PTE_V){
    80001368:	8b85                	andi	a5,a5,1
    8000136a:	d7fd                	beqz	a5,80001358 <freewalk+0x2a>
      panic("freewalk: leaf");
    8000136c:	00006517          	auipc	a0,0x6
    80001370:	dcc50513          	addi	a0,a0,-564 # 80007138 <etext+0x138>
    80001374:	c6cff0ef          	jal	800007e0 <panic>
    }
  }
  kfree((void*)pagetable);
    80001378:	8552                	mv	a0,s4
    8000137a:	ea2ff0ef          	jal	80000a1c <kfree>
}
    8000137e:	70a2                	ld	ra,40(sp)
    80001380:	7402                	ld	s0,32(sp)
    80001382:	64e2                	ld	s1,24(sp)
    80001384:	6942                	ld	s2,16(sp)
    80001386:	69a2                	ld	s3,8(sp)
    80001388:	6a02                	ld	s4,0(sp)
    8000138a:	6145                	addi	sp,sp,48
    8000138c:	8082                	ret

000000008000138e <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    8000138e:	1101                	addi	sp,sp,-32
    80001390:	ec06                	sd	ra,24(sp)
    80001392:	e822                	sd	s0,16(sp)
    80001394:	e426                	sd	s1,8(sp)
    80001396:	1000                	addi	s0,sp,32
    80001398:	84aa                	mv	s1,a0
  if(sz > 0)
    8000139a:	e989                	bnez	a1,800013ac <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    8000139c:	8526                	mv	a0,s1
    8000139e:	f91ff0ef          	jal	8000132e <freewalk>
}
    800013a2:	60e2                	ld	ra,24(sp)
    800013a4:	6442                	ld	s0,16(sp)
    800013a6:	64a2                	ld	s1,8(sp)
    800013a8:	6105                	addi	sp,sp,32
    800013aa:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    800013ac:	6785                	lui	a5,0x1
    800013ae:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800013b0:	95be                	add	a1,a1,a5
    800013b2:	4685                	li	a3,1
    800013b4:	00c5d613          	srli	a2,a1,0xc
    800013b8:	4581                	li	a1,0
    800013ba:	e01ff0ef          	jal	800011ba <uvmunmap>
    800013be:	bff9                	j	8000139c <uvmfree+0xe>

00000000800013c0 <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    800013c0:	ce49                	beqz	a2,8000145a <uvmcopy+0x9a>
{
    800013c2:	715d                	addi	sp,sp,-80
    800013c4:	e486                	sd	ra,72(sp)
    800013c6:	e0a2                	sd	s0,64(sp)
    800013c8:	fc26                	sd	s1,56(sp)
    800013ca:	f84a                	sd	s2,48(sp)
    800013cc:	f44e                	sd	s3,40(sp)
    800013ce:	f052                	sd	s4,32(sp)
    800013d0:	ec56                	sd	s5,24(sp)
    800013d2:	e85a                	sd	s6,16(sp)
    800013d4:	e45e                	sd	s7,8(sp)
    800013d6:	0880                	addi	s0,sp,80
    800013d8:	8aaa                	mv	s5,a0
    800013da:	8b2e                	mv	s6,a1
    800013dc:	8a32                	mv	s4,a2
  for(i = 0; i < sz; i += PGSIZE){
    800013de:	4481                	li	s1,0
    800013e0:	a029                	j	800013ea <uvmcopy+0x2a>
    800013e2:	6785                	lui	a5,0x1
    800013e4:	94be                	add	s1,s1,a5
    800013e6:	0544fe63          	bgeu	s1,s4,80001442 <uvmcopy+0x82>
    if((pte = walk(old, i, 0)) == 0)
    800013ea:	4601                	li	a2,0
    800013ec:	85a6                	mv	a1,s1
    800013ee:	8556                	mv	a0,s5
    800013f0:	b27ff0ef          	jal	80000f16 <walk>
    800013f4:	d57d                	beqz	a0,800013e2 <uvmcopy+0x22>
      continue;   // page table entry hasn't been allocated
    if((*pte & PTE_V) == 0)
    800013f6:	6118                	ld	a4,0(a0)
    800013f8:	00177793          	andi	a5,a4,1
    800013fc:	d3fd                	beqz	a5,800013e2 <uvmcopy+0x22>
      continue;   // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    800013fe:	00a75593          	srli	a1,a4,0xa
    80001402:	00c59b93          	slli	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    80001406:	3ff77913          	andi	s2,a4,1023
    if((mem = kalloc()) == 0)
    8000140a:	ef4ff0ef          	jal	80000afe <kalloc>
    8000140e:	89aa                	mv	s3,a0
    80001410:	c105                	beqz	a0,80001430 <uvmcopy+0x70>
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    80001412:	6605                	lui	a2,0x1
    80001414:	85de                	mv	a1,s7
    80001416:	8e9ff0ef          	jal	80000cfe <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    8000141a:	874a                	mv	a4,s2
    8000141c:	86ce                	mv	a3,s3
    8000141e:	6605                	lui	a2,0x1
    80001420:	85a6                	mv	a1,s1
    80001422:	855a                	mv	a0,s6
    80001424:	bcbff0ef          	jal	80000fee <mappages>
    80001428:	dd4d                	beqz	a0,800013e2 <uvmcopy+0x22>
      kfree(mem);
    8000142a:	854e                	mv	a0,s3
    8000142c:	df0ff0ef          	jal	80000a1c <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001430:	4685                	li	a3,1
    80001432:	00c4d613          	srli	a2,s1,0xc
    80001436:	4581                	li	a1,0
    80001438:	855a                	mv	a0,s6
    8000143a:	d81ff0ef          	jal	800011ba <uvmunmap>
  return -1;
    8000143e:	557d                	li	a0,-1
    80001440:	a011                	j	80001444 <uvmcopy+0x84>
  return 0;
    80001442:	4501                	li	a0,0
}
    80001444:	60a6                	ld	ra,72(sp)
    80001446:	6406                	ld	s0,64(sp)
    80001448:	74e2                	ld	s1,56(sp)
    8000144a:	7942                	ld	s2,48(sp)
    8000144c:	79a2                	ld	s3,40(sp)
    8000144e:	7a02                	ld	s4,32(sp)
    80001450:	6ae2                	ld	s5,24(sp)
    80001452:	6b42                	ld	s6,16(sp)
    80001454:	6ba2                	ld	s7,8(sp)
    80001456:	6161                	addi	sp,sp,80
    80001458:	8082                	ret
  return 0;
    8000145a:	4501                	li	a0,0
}
    8000145c:	8082                	ret

000000008000145e <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    8000145e:	1141                	addi	sp,sp,-16
    80001460:	e406                	sd	ra,8(sp)
    80001462:	e022                	sd	s0,0(sp)
    80001464:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    80001466:	4601                	li	a2,0
    80001468:	aafff0ef          	jal	80000f16 <walk>
  if(pte == 0)
    8000146c:	c901                	beqz	a0,8000147c <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    8000146e:	611c                	ld	a5,0(a0)
    80001470:	9bbd                	andi	a5,a5,-17
    80001472:	e11c                	sd	a5,0(a0)
}
    80001474:	60a2                	ld	ra,8(sp)
    80001476:	6402                	ld	s0,0(sp)
    80001478:	0141                	addi	sp,sp,16
    8000147a:	8082                	ret
    panic("uvmclear");
    8000147c:	00006517          	auipc	a0,0x6
    80001480:	ccc50513          	addi	a0,a0,-820 # 80007148 <etext+0x148>
    80001484:	b5cff0ef          	jal	800007e0 <panic>

0000000080001488 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    80001488:	c6dd                	beqz	a3,80001536 <copyinstr+0xae>
{
    8000148a:	715d                	addi	sp,sp,-80
    8000148c:	e486                	sd	ra,72(sp)
    8000148e:	e0a2                	sd	s0,64(sp)
    80001490:	fc26                	sd	s1,56(sp)
    80001492:	f84a                	sd	s2,48(sp)
    80001494:	f44e                	sd	s3,40(sp)
    80001496:	f052                	sd	s4,32(sp)
    80001498:	ec56                	sd	s5,24(sp)
    8000149a:	e85a                	sd	s6,16(sp)
    8000149c:	e45e                	sd	s7,8(sp)
    8000149e:	0880                	addi	s0,sp,80
    800014a0:	8a2a                	mv	s4,a0
    800014a2:	8b2e                	mv	s6,a1
    800014a4:	8bb2                	mv	s7,a2
    800014a6:	8936                	mv	s2,a3
    va0 = PGROUNDDOWN(srcva);
    800014a8:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    800014aa:	6985                	lui	s3,0x1
    800014ac:	a825                	j	800014e4 <copyinstr+0x5c>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    800014ae:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    800014b2:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    800014b4:	37fd                	addiw	a5,a5,-1
    800014b6:	0007851b          	sext.w	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    800014ba:	60a6                	ld	ra,72(sp)
    800014bc:	6406                	ld	s0,64(sp)
    800014be:	74e2                	ld	s1,56(sp)
    800014c0:	7942                	ld	s2,48(sp)
    800014c2:	79a2                	ld	s3,40(sp)
    800014c4:	7a02                	ld	s4,32(sp)
    800014c6:	6ae2                	ld	s5,24(sp)
    800014c8:	6b42                	ld	s6,16(sp)
    800014ca:	6ba2                	ld	s7,8(sp)
    800014cc:	6161                	addi	sp,sp,80
    800014ce:	8082                	ret
    800014d0:	fff90713          	addi	a4,s2,-1 # fff <_entry-0x7ffff001>
    800014d4:	9742                	add	a4,a4,a6
      --max;
    800014d6:	40b70933          	sub	s2,a4,a1
    srcva = va0 + PGSIZE;
    800014da:	01348bb3          	add	s7,s1,s3
  while(got_null == 0 && max > 0){
    800014de:	04e58463          	beq	a1,a4,80001526 <copyinstr+0x9e>
{
    800014e2:	8b3e                	mv	s6,a5
    va0 = PGROUNDDOWN(srcva);
    800014e4:	015bf4b3          	and	s1,s7,s5
    pa0 = walkaddr(pagetable, va0);
    800014e8:	85a6                	mv	a1,s1
    800014ea:	8552                	mv	a0,s4
    800014ec:	ac5ff0ef          	jal	80000fb0 <walkaddr>
    if(pa0 == 0)
    800014f0:	cd0d                	beqz	a0,8000152a <copyinstr+0xa2>
    n = PGSIZE - (srcva - va0);
    800014f2:	417486b3          	sub	a3,s1,s7
    800014f6:	96ce                	add	a3,a3,s3
    if(n > max)
    800014f8:	00d97363          	bgeu	s2,a3,800014fe <copyinstr+0x76>
    800014fc:	86ca                	mv	a3,s2
    char *p = (char *) (pa0 + (srcva - va0));
    800014fe:	955e                	add	a0,a0,s7
    80001500:	8d05                	sub	a0,a0,s1
    while(n > 0){
    80001502:	c695                	beqz	a3,8000152e <copyinstr+0xa6>
    80001504:	87da                	mv	a5,s6
    80001506:	885a                	mv	a6,s6
      if(*p == '\0'){
    80001508:	41650633          	sub	a2,a0,s6
    while(n > 0){
    8000150c:	96da                	add	a3,a3,s6
    8000150e:	85be                	mv	a1,a5
      if(*p == '\0'){
    80001510:	00f60733          	add	a4,a2,a5
    80001514:	00074703          	lbu	a4,0(a4)
    80001518:	db59                	beqz	a4,800014ae <copyinstr+0x26>
        *dst = *p;
    8000151a:	00e78023          	sb	a4,0(a5)
      dst++;
    8000151e:	0785                	addi	a5,a5,1
    while(n > 0){
    80001520:	fed797e3          	bne	a5,a3,8000150e <copyinstr+0x86>
    80001524:	b775                	j	800014d0 <copyinstr+0x48>
    80001526:	4781                	li	a5,0
    80001528:	b771                	j	800014b4 <copyinstr+0x2c>
      return -1;
    8000152a:	557d                	li	a0,-1
    8000152c:	b779                	j	800014ba <copyinstr+0x32>
    srcva = va0 + PGSIZE;
    8000152e:	6b85                	lui	s7,0x1
    80001530:	9ba6                	add	s7,s7,s1
    80001532:	87da                	mv	a5,s6
    80001534:	b77d                	j	800014e2 <copyinstr+0x5a>
  int got_null = 0;
    80001536:	4781                	li	a5,0
  if(got_null){
    80001538:	37fd                	addiw	a5,a5,-1
    8000153a:	0007851b          	sext.w	a0,a5
}
    8000153e:	8082                	ret

0000000080001540 <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    80001540:	1141                	addi	sp,sp,-16
    80001542:	e406                	sd	ra,8(sp)
    80001544:	e022                	sd	s0,0(sp)
    80001546:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    80001548:	4601                	li	a2,0
    8000154a:	9cdff0ef          	jal	80000f16 <walk>
  if (pte == 0) {
    8000154e:	c519                	beqz	a0,8000155c <ismapped+0x1c>
    return 0;
  }
  if (*pte & PTE_V){
    80001550:	6108                	ld	a0,0(a0)
    80001552:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    80001554:	60a2                	ld	ra,8(sp)
    80001556:	6402                	ld	s0,0(sp)
    80001558:	0141                	addi	sp,sp,16
    8000155a:	8082                	ret
    return 0;
    8000155c:	4501                	li	a0,0
    8000155e:	bfdd                	j	80001554 <ismapped+0x14>

0000000080001560 <vmfault>:
{
    80001560:	7179                	addi	sp,sp,-48
    80001562:	f406                	sd	ra,40(sp)
    80001564:	f022                	sd	s0,32(sp)
    80001566:	ec26                	sd	s1,24(sp)
    80001568:	e44e                	sd	s3,8(sp)
    8000156a:	1800                	addi	s0,sp,48
    8000156c:	89aa                	mv	s3,a0
    8000156e:	84ae                	mv	s1,a1
  struct proc *p = myproc();
    80001570:	35e000ef          	jal	800018ce <myproc>
  if (va >= p->sz)
    80001574:	653c                	ld	a5,72(a0)
    80001576:	00f4ea63          	bltu	s1,a5,8000158a <vmfault+0x2a>
    return 0;
    8000157a:	4981                	li	s3,0
}
    8000157c:	854e                	mv	a0,s3
    8000157e:	70a2                	ld	ra,40(sp)
    80001580:	7402                	ld	s0,32(sp)
    80001582:	64e2                	ld	s1,24(sp)
    80001584:	69a2                	ld	s3,8(sp)
    80001586:	6145                	addi	sp,sp,48
    80001588:	8082                	ret
    8000158a:	e84a                	sd	s2,16(sp)
    8000158c:	892a                	mv	s2,a0
  va = PGROUNDDOWN(va);
    8000158e:	77fd                	lui	a5,0xfffff
    80001590:	8cfd                	and	s1,s1,a5
  if(ismapped(pagetable, va)) {
    80001592:	85a6                	mv	a1,s1
    80001594:	854e                	mv	a0,s3
    80001596:	fabff0ef          	jal	80001540 <ismapped>
    return 0;
    8000159a:	4981                	li	s3,0
  if(ismapped(pagetable, va)) {
    8000159c:	c119                	beqz	a0,800015a2 <vmfault+0x42>
    8000159e:	6942                	ld	s2,16(sp)
    800015a0:	bff1                	j	8000157c <vmfault+0x1c>
    800015a2:	e052                	sd	s4,0(sp)
  mem = (uint64) kalloc();
    800015a4:	d5aff0ef          	jal	80000afe <kalloc>
    800015a8:	8a2a                	mv	s4,a0
  if(mem == 0)
    800015aa:	c90d                	beqz	a0,800015dc <vmfault+0x7c>
  mem = (uint64) kalloc();
    800015ac:	89aa                	mv	s3,a0
  memset((void *) mem, 0, PGSIZE);
    800015ae:	6605                	lui	a2,0x1
    800015b0:	4581                	li	a1,0
    800015b2:	ef0ff0ef          	jal	80000ca2 <memset>
  if (mappages(p->pagetable, va, PGSIZE, mem, PTE_W|PTE_U|PTE_R) != 0) {
    800015b6:	4759                	li	a4,22
    800015b8:	86d2                	mv	a3,s4
    800015ba:	6605                	lui	a2,0x1
    800015bc:	85a6                	mv	a1,s1
    800015be:	05093503          	ld	a0,80(s2)
    800015c2:	a2dff0ef          	jal	80000fee <mappages>
    800015c6:	e501                	bnez	a0,800015ce <vmfault+0x6e>
    800015c8:	6942                	ld	s2,16(sp)
    800015ca:	6a02                	ld	s4,0(sp)
    800015cc:	bf45                	j	8000157c <vmfault+0x1c>
    kfree((void *)mem);
    800015ce:	8552                	mv	a0,s4
    800015d0:	c4cff0ef          	jal	80000a1c <kfree>
    return 0;
    800015d4:	4981                	li	s3,0
    800015d6:	6942                	ld	s2,16(sp)
    800015d8:	6a02                	ld	s4,0(sp)
    800015da:	b74d                	j	8000157c <vmfault+0x1c>
    800015dc:	6942                	ld	s2,16(sp)
    800015de:	6a02                	ld	s4,0(sp)
    800015e0:	bf71                	j	8000157c <vmfault+0x1c>

00000000800015e2 <copyout>:
  while(len > 0){
    800015e2:	c2cd                	beqz	a3,80001684 <copyout+0xa2>
{
    800015e4:	711d                	addi	sp,sp,-96
    800015e6:	ec86                	sd	ra,88(sp)
    800015e8:	e8a2                	sd	s0,80(sp)
    800015ea:	e4a6                	sd	s1,72(sp)
    800015ec:	f852                	sd	s4,48(sp)
    800015ee:	f05a                	sd	s6,32(sp)
    800015f0:	ec5e                	sd	s7,24(sp)
    800015f2:	e862                	sd	s8,16(sp)
    800015f4:	1080                	addi	s0,sp,96
    800015f6:	8c2a                	mv	s8,a0
    800015f8:	8b2e                	mv	s6,a1
    800015fa:	8bb2                	mv	s7,a2
    800015fc:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(dstva);
    800015fe:	74fd                	lui	s1,0xfffff
    80001600:	8ced                	and	s1,s1,a1
    if(va0 >= MAXVA)
    80001602:	57fd                	li	a5,-1
    80001604:	83e9                	srli	a5,a5,0x1a
    80001606:	0897e163          	bltu	a5,s1,80001688 <copyout+0xa6>
    8000160a:	e0ca                	sd	s2,64(sp)
    8000160c:	fc4e                	sd	s3,56(sp)
    8000160e:	f456                	sd	s5,40(sp)
    80001610:	e466                	sd	s9,8(sp)
    80001612:	e06a                	sd	s10,0(sp)
    80001614:	6d05                	lui	s10,0x1
    80001616:	8cbe                	mv	s9,a5
    80001618:	a015                	j	8000163c <copyout+0x5a>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    8000161a:	409b0533          	sub	a0,s6,s1
    8000161e:	0009861b          	sext.w	a2,s3
    80001622:	85de                	mv	a1,s7
    80001624:	954a                	add	a0,a0,s2
    80001626:	ed8ff0ef          	jal	80000cfe <memmove>
    len -= n;
    8000162a:	413a0a33          	sub	s4,s4,s3
    src += n;
    8000162e:	9bce                	add	s7,s7,s3
  while(len > 0){
    80001630:	040a0363          	beqz	s4,80001676 <copyout+0x94>
    if(va0 >= MAXVA)
    80001634:	055cec63          	bltu	s9,s5,8000168c <copyout+0xaa>
    80001638:	84d6                	mv	s1,s5
    8000163a:	8b56                	mv	s6,s5
    pa0 = walkaddr(pagetable, va0);
    8000163c:	85a6                	mv	a1,s1
    8000163e:	8562                	mv	a0,s8
    80001640:	971ff0ef          	jal	80000fb0 <walkaddr>
    80001644:	892a                	mv	s2,a0
    if(pa0 == 0) {
    80001646:	e901                	bnez	a0,80001656 <copyout+0x74>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    80001648:	4601                	li	a2,0
    8000164a:	85a6                	mv	a1,s1
    8000164c:	8562                	mv	a0,s8
    8000164e:	f13ff0ef          	jal	80001560 <vmfault>
    80001652:	892a                	mv	s2,a0
    80001654:	c139                	beqz	a0,8000169a <copyout+0xb8>
    pte = walk(pagetable, va0, 0);
    80001656:	4601                	li	a2,0
    80001658:	85a6                	mv	a1,s1
    8000165a:	8562                	mv	a0,s8
    8000165c:	8bbff0ef          	jal	80000f16 <walk>
    if((*pte & PTE_W) == 0)
    80001660:	611c                	ld	a5,0(a0)
    80001662:	8b91                	andi	a5,a5,4
    80001664:	c3b1                	beqz	a5,800016a8 <copyout+0xc6>
    n = PGSIZE - (dstva - va0);
    80001666:	01a48ab3          	add	s5,s1,s10
    8000166a:	416a89b3          	sub	s3,s5,s6
    if(n > len)
    8000166e:	fb3a76e3          	bgeu	s4,s3,8000161a <copyout+0x38>
    80001672:	89d2                	mv	s3,s4
    80001674:	b75d                	j	8000161a <copyout+0x38>
  return 0;
    80001676:	4501                	li	a0,0
    80001678:	6906                	ld	s2,64(sp)
    8000167a:	79e2                	ld	s3,56(sp)
    8000167c:	7aa2                	ld	s5,40(sp)
    8000167e:	6ca2                	ld	s9,8(sp)
    80001680:	6d02                	ld	s10,0(sp)
    80001682:	a80d                	j	800016b4 <copyout+0xd2>
    80001684:	4501                	li	a0,0
}
    80001686:	8082                	ret
      return -1;
    80001688:	557d                	li	a0,-1
    8000168a:	a02d                	j	800016b4 <copyout+0xd2>
    8000168c:	557d                	li	a0,-1
    8000168e:	6906                	ld	s2,64(sp)
    80001690:	79e2                	ld	s3,56(sp)
    80001692:	7aa2                	ld	s5,40(sp)
    80001694:	6ca2                	ld	s9,8(sp)
    80001696:	6d02                	ld	s10,0(sp)
    80001698:	a831                	j	800016b4 <copyout+0xd2>
        return -1;
    8000169a:	557d                	li	a0,-1
    8000169c:	6906                	ld	s2,64(sp)
    8000169e:	79e2                	ld	s3,56(sp)
    800016a0:	7aa2                	ld	s5,40(sp)
    800016a2:	6ca2                	ld	s9,8(sp)
    800016a4:	6d02                	ld	s10,0(sp)
    800016a6:	a039                	j	800016b4 <copyout+0xd2>
      return -1;
    800016a8:	557d                	li	a0,-1
    800016aa:	6906                	ld	s2,64(sp)
    800016ac:	79e2                	ld	s3,56(sp)
    800016ae:	7aa2                	ld	s5,40(sp)
    800016b0:	6ca2                	ld	s9,8(sp)
    800016b2:	6d02                	ld	s10,0(sp)
}
    800016b4:	60e6                	ld	ra,88(sp)
    800016b6:	6446                	ld	s0,80(sp)
    800016b8:	64a6                	ld	s1,72(sp)
    800016ba:	7a42                	ld	s4,48(sp)
    800016bc:	7b02                	ld	s6,32(sp)
    800016be:	6be2                	ld	s7,24(sp)
    800016c0:	6c42                	ld	s8,16(sp)
    800016c2:	6125                	addi	sp,sp,96
    800016c4:	8082                	ret

00000000800016c6 <copyin>:
  while(len > 0){
    800016c6:	c6c9                	beqz	a3,80001750 <copyin+0x8a>
{
    800016c8:	715d                	addi	sp,sp,-80
    800016ca:	e486                	sd	ra,72(sp)
    800016cc:	e0a2                	sd	s0,64(sp)
    800016ce:	fc26                	sd	s1,56(sp)
    800016d0:	f84a                	sd	s2,48(sp)
    800016d2:	f44e                	sd	s3,40(sp)
    800016d4:	f052                	sd	s4,32(sp)
    800016d6:	ec56                	sd	s5,24(sp)
    800016d8:	e85a                	sd	s6,16(sp)
    800016da:	e45e                	sd	s7,8(sp)
    800016dc:	e062                	sd	s8,0(sp)
    800016de:	0880                	addi	s0,sp,80
    800016e0:	8baa                	mv	s7,a0
    800016e2:	8aae                	mv	s5,a1
    800016e4:	8932                	mv	s2,a2
    800016e6:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(srcva);
    800016e8:	7c7d                	lui	s8,0xfffff
    n = PGSIZE - (srcva - va0);
    800016ea:	6b05                	lui	s6,0x1
    800016ec:	a035                	j	80001718 <copyin+0x52>
    800016ee:	412984b3          	sub	s1,s3,s2
    800016f2:	94da                	add	s1,s1,s6
    if(n > len)
    800016f4:	009a7363          	bgeu	s4,s1,800016fa <copyin+0x34>
    800016f8:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    800016fa:	413905b3          	sub	a1,s2,s3
    800016fe:	0004861b          	sext.w	a2,s1
    80001702:	95aa                	add	a1,a1,a0
    80001704:	8556                	mv	a0,s5
    80001706:	df8ff0ef          	jal	80000cfe <memmove>
    len -= n;
    8000170a:	409a0a33          	sub	s4,s4,s1
    dst += n;
    8000170e:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    80001710:	01698933          	add	s2,s3,s6
  while(len > 0){
    80001714:	020a0163          	beqz	s4,80001736 <copyin+0x70>
    va0 = PGROUNDDOWN(srcva);
    80001718:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    8000171c:	85ce                	mv	a1,s3
    8000171e:	855e                	mv	a0,s7
    80001720:	891ff0ef          	jal	80000fb0 <walkaddr>
    if(pa0 == 0) {
    80001724:	f569                	bnez	a0,800016ee <copyin+0x28>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    80001726:	4601                	li	a2,0
    80001728:	85ce                	mv	a1,s3
    8000172a:	855e                	mv	a0,s7
    8000172c:	e35ff0ef          	jal	80001560 <vmfault>
    80001730:	fd5d                	bnez	a0,800016ee <copyin+0x28>
        return -1;
    80001732:	557d                	li	a0,-1
    80001734:	a011                	j	80001738 <copyin+0x72>
  return 0;
    80001736:	4501                	li	a0,0
}
    80001738:	60a6                	ld	ra,72(sp)
    8000173a:	6406                	ld	s0,64(sp)
    8000173c:	74e2                	ld	s1,56(sp)
    8000173e:	7942                	ld	s2,48(sp)
    80001740:	79a2                	ld	s3,40(sp)
    80001742:	7a02                	ld	s4,32(sp)
    80001744:	6ae2                	ld	s5,24(sp)
    80001746:	6b42                	ld	s6,16(sp)
    80001748:	6ba2                	ld	s7,8(sp)
    8000174a:	6c02                	ld	s8,0(sp)
    8000174c:	6161                	addi	sp,sp,80
    8000174e:	8082                	ret
  return 0;
    80001750:	4501                	li	a0,0
}
    80001752:	8082                	ret

0000000080001754 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    80001754:	7139                	addi	sp,sp,-64
    80001756:	fc06                	sd	ra,56(sp)
    80001758:	f822                	sd	s0,48(sp)
    8000175a:	f426                	sd	s1,40(sp)
    8000175c:	f04a                	sd	s2,32(sp)
    8000175e:	ec4e                	sd	s3,24(sp)
    80001760:	e852                	sd	s4,16(sp)
    80001762:	e456                	sd	s5,8(sp)
    80001764:	e05a                	sd	s6,0(sp)
    80001766:	0080                	addi	s0,sp,64
    80001768:	8a2a                	mv	s4,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    8000176a:	00011497          	auipc	s1,0x11
    8000176e:	06e48493          	addi	s1,s1,110 # 800127d8 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    80001772:	8b26                	mv	s6,s1
    80001774:	ff8f6937          	lui	s2,0xff8f6
    80001778:	c2990913          	addi	s2,s2,-983 # ffffffffff8f5c29 <end+0xffffffff7f8d1c51>
    8000177c:	093e                	slli	s2,s2,0xf
    8000177e:	ae190913          	addi	s2,s2,-1311
    80001782:	0932                	slli	s2,s2,0xc
    80001784:	47b90913          	addi	s2,s2,1147
    80001788:	0936                	slli	s2,s2,0xd
    8000178a:	c2990913          	addi	s2,s2,-983
    8000178e:	040009b7          	lui	s3,0x4000
    80001792:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001794:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001796:	00017a97          	auipc	s5,0x17
    8000179a:	442a8a93          	addi	s5,s5,1090 # 80018bd8 <tickslock>
    char *pa = kalloc();
    8000179e:	b60ff0ef          	jal	80000afe <kalloc>
    800017a2:	862a                	mv	a2,a0
    if(pa == 0)
    800017a4:	cd15                	beqz	a0,800017e0 <proc_mapstacks+0x8c>
    uint64 va = KSTACK((int) (p - proc));
    800017a6:	416485b3          	sub	a1,s1,s6
    800017aa:	8591                	srai	a1,a1,0x4
    800017ac:	032585b3          	mul	a1,a1,s2
    800017b0:	2585                	addiw	a1,a1,1
    800017b2:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    800017b6:	4719                	li	a4,6
    800017b8:	6685                	lui	a3,0x1
    800017ba:	40b985b3          	sub	a1,s3,a1
    800017be:	8552                	mv	a0,s4
    800017c0:	8dfff0ef          	jal	8000109e <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    800017c4:	19048493          	addi	s1,s1,400
    800017c8:	fd549be3          	bne	s1,s5,8000179e <proc_mapstacks+0x4a>
  }
}
    800017cc:	70e2                	ld	ra,56(sp)
    800017ce:	7442                	ld	s0,48(sp)
    800017d0:	74a2                	ld	s1,40(sp)
    800017d2:	7902                	ld	s2,32(sp)
    800017d4:	69e2                	ld	s3,24(sp)
    800017d6:	6a42                	ld	s4,16(sp)
    800017d8:	6aa2                	ld	s5,8(sp)
    800017da:	6b02                	ld	s6,0(sp)
    800017dc:	6121                	addi	sp,sp,64
    800017de:	8082                	ret
      panic("kalloc");
    800017e0:	00006517          	auipc	a0,0x6
    800017e4:	97850513          	addi	a0,a0,-1672 # 80007158 <etext+0x158>
    800017e8:	ff9fe0ef          	jal	800007e0 <panic>

00000000800017ec <procinit>:

// initialize the proc table.
void
procinit(void)
{
    800017ec:	7139                	addi	sp,sp,-64
    800017ee:	fc06                	sd	ra,56(sp)
    800017f0:	f822                	sd	s0,48(sp)
    800017f2:	f426                	sd	s1,40(sp)
    800017f4:	f04a                	sd	s2,32(sp)
    800017f6:	ec4e                	sd	s3,24(sp)
    800017f8:	e852                	sd	s4,16(sp)
    800017fa:	e456                	sd	s5,8(sp)
    800017fc:	e05a                	sd	s6,0(sp)
    800017fe:	0080                	addi	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80001800:	00006597          	auipc	a1,0x6
    80001804:	96058593          	addi	a1,a1,-1696 # 80007160 <etext+0x160>
    80001808:	00011517          	auipc	a0,0x11
    8000180c:	ba050513          	addi	a0,a0,-1120 # 800123a8 <pid_lock>
    80001810:	b3eff0ef          	jal	80000b4e <initlock>
  initlock(&wait_lock, "wait_lock");
    80001814:	00006597          	auipc	a1,0x6
    80001818:	95458593          	addi	a1,a1,-1708 # 80007168 <etext+0x168>
    8000181c:	00011517          	auipc	a0,0x11
    80001820:	ba450513          	addi	a0,a0,-1116 # 800123c0 <wait_lock>
    80001824:	b2aff0ef          	jal	80000b4e <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001828:	00011497          	auipc	s1,0x11
    8000182c:	fb048493          	addi	s1,s1,-80 # 800127d8 <proc>
      initlock(&p->lock, "proc");
    80001830:	00006b17          	auipc	s6,0x6
    80001834:	948b0b13          	addi	s6,s6,-1720 # 80007178 <etext+0x178>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    80001838:	8aa6                	mv	s5,s1
    8000183a:	ff8f6937          	lui	s2,0xff8f6
    8000183e:	c2990913          	addi	s2,s2,-983 # ffffffffff8f5c29 <end+0xffffffff7f8d1c51>
    80001842:	093e                	slli	s2,s2,0xf
    80001844:	ae190913          	addi	s2,s2,-1311
    80001848:	0932                	slli	s2,s2,0xc
    8000184a:	47b90913          	addi	s2,s2,1147
    8000184e:	0936                	slli	s2,s2,0xd
    80001850:	c2990913          	addi	s2,s2,-983
    80001854:	040009b7          	lui	s3,0x4000
    80001858:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    8000185a:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    8000185c:	00017a17          	auipc	s4,0x17
    80001860:	37ca0a13          	addi	s4,s4,892 # 80018bd8 <tickslock>
      initlock(&p->lock, "proc");
    80001864:	85da                	mv	a1,s6
    80001866:	8526                	mv	a0,s1
    80001868:	ae6ff0ef          	jal	80000b4e <initlock>
      p->state = UNUSED;
    8000186c:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    80001870:	415487b3          	sub	a5,s1,s5
    80001874:	8791                	srai	a5,a5,0x4
    80001876:	032787b3          	mul	a5,a5,s2
    8000187a:	2785                	addiw	a5,a5,1 # fffffffffffff001 <end+0xffffffff7ffdb029>
    8000187c:	00d7979b          	slliw	a5,a5,0xd
    80001880:	40f987b3          	sub	a5,s3,a5
    80001884:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    80001886:	19048493          	addi	s1,s1,400
    8000188a:	fd449de3          	bne	s1,s4,80001864 <procinit+0x78>
  }
}
    8000188e:	70e2                	ld	ra,56(sp)
    80001890:	7442                	ld	s0,48(sp)
    80001892:	74a2                	ld	s1,40(sp)
    80001894:	7902                	ld	s2,32(sp)
    80001896:	69e2                	ld	s3,24(sp)
    80001898:	6a42                	ld	s4,16(sp)
    8000189a:	6aa2                	ld	s5,8(sp)
    8000189c:	6b02                	ld	s6,0(sp)
    8000189e:	6121                	addi	sp,sp,64
    800018a0:	8082                	ret

00000000800018a2 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    800018a2:	1141                	addi	sp,sp,-16
    800018a4:	e422                	sd	s0,8(sp)
    800018a6:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    800018a8:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    800018aa:	2501                	sext.w	a0,a0
    800018ac:	6422                	ld	s0,8(sp)
    800018ae:	0141                	addi	sp,sp,16
    800018b0:	8082                	ret

00000000800018b2 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    800018b2:	1141                	addi	sp,sp,-16
    800018b4:	e422                	sd	s0,8(sp)
    800018b6:	0800                	addi	s0,sp,16
    800018b8:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    800018ba:	2781                	sext.w	a5,a5
    800018bc:	079e                	slli	a5,a5,0x7
  return c;
}
    800018be:	00011517          	auipc	a0,0x11
    800018c2:	b1a50513          	addi	a0,a0,-1254 # 800123d8 <cpus>
    800018c6:	953e                	add	a0,a0,a5
    800018c8:	6422                	ld	s0,8(sp)
    800018ca:	0141                	addi	sp,sp,16
    800018cc:	8082                	ret

00000000800018ce <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    800018ce:	1101                	addi	sp,sp,-32
    800018d0:	ec06                	sd	ra,24(sp)
    800018d2:	e822                	sd	s0,16(sp)
    800018d4:	e426                	sd	s1,8(sp)
    800018d6:	1000                	addi	s0,sp,32
  push_off();
    800018d8:	ab6ff0ef          	jal	80000b8e <push_off>
    800018dc:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    800018de:	2781                	sext.w	a5,a5
    800018e0:	079e                	slli	a5,a5,0x7
    800018e2:	00011717          	auipc	a4,0x11
    800018e6:	ac670713          	addi	a4,a4,-1338 # 800123a8 <pid_lock>
    800018ea:	97ba                	add	a5,a5,a4
    800018ec:	7b84                	ld	s1,48(a5)
  pop_off();
    800018ee:	b24ff0ef          	jal	80000c12 <pop_off>
  return p;
}
    800018f2:	8526                	mv	a0,s1
    800018f4:	60e2                	ld	ra,24(sp)
    800018f6:	6442                	ld	s0,16(sp)
    800018f8:	64a2                	ld	s1,8(sp)
    800018fa:	6105                	addi	sp,sp,32
    800018fc:	8082                	ret

00000000800018fe <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    800018fe:	7179                	addi	sp,sp,-48
    80001900:	f406                	sd	ra,40(sp)
    80001902:	f022                	sd	s0,32(sp)
    80001904:	ec26                	sd	s1,24(sp)
    80001906:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80001908:	fc7ff0ef          	jal	800018ce <myproc>
    8000190c:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    8000190e:	b58ff0ef          	jal	80000c66 <release>

  if (first) {
    80001912:	00009797          	auipc	a5,0x9
    80001916:	93e7a783          	lw	a5,-1730(a5) # 8000a250 <first.1>
    8000191a:	cf8d                	beqz	a5,80001954 <forkret+0x56>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    8000191c:	4505                	li	a0,1
    8000191e:	5a9010ef          	jal	800036c6 <fsinit>

    first = 0;
    80001922:	00009797          	auipc	a5,0x9
    80001926:	9207a723          	sw	zero,-1746(a5) # 8000a250 <first.1>
    // ensure other cores see first=0.
    __sync_synchronize();
    8000192a:	0330000f          	fence	rw,rw

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){ "/init", 0 });
    8000192e:	00006517          	auipc	a0,0x6
    80001932:	85250513          	addi	a0,a0,-1966 # 80007180 <etext+0x180>
    80001936:	fca43823          	sd	a0,-48(s0)
    8000193a:	fc043c23          	sd	zero,-40(s0)
    8000193e:	fd040593          	addi	a1,s0,-48
    80001942:	6bf020ef          	jal	80004800 <kexec>
    80001946:	6cbc                	ld	a5,88(s1)
    80001948:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    8000194a:	6cbc                	ld	a5,88(s1)
    8000194c:	7bb8                	ld	a4,112(a5)
    8000194e:	57fd                	li	a5,-1
    80001950:	02f70d63          	beq	a4,a5,8000198a <forkret+0x8c>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001954:	42f000ef          	jal	80002582 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001958:	68a8                	ld	a0,80(s1)
    8000195a:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    8000195c:	04000737          	lui	a4,0x4000
    80001960:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001962:	0732                	slli	a4,a4,0xc
    80001964:	00004797          	auipc	a5,0x4
    80001968:	73878793          	addi	a5,a5,1848 # 8000609c <userret>
    8000196c:	00004697          	auipc	a3,0x4
    80001970:	69468693          	addi	a3,a3,1684 # 80006000 <_trampoline>
    80001974:	8f95                	sub	a5,a5,a3
    80001976:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001978:	577d                	li	a4,-1
    8000197a:	177e                	slli	a4,a4,0x3f
    8000197c:	8d59                	or	a0,a0,a4
    8000197e:	9782                	jalr	a5
}
    80001980:	70a2                	ld	ra,40(sp)
    80001982:	7402                	ld	s0,32(sp)
    80001984:	64e2                	ld	s1,24(sp)
    80001986:	6145                	addi	sp,sp,48
    80001988:	8082                	ret
      panic("exec");
    8000198a:	00005517          	auipc	a0,0x5
    8000198e:	7fe50513          	addi	a0,a0,2046 # 80007188 <etext+0x188>
    80001992:	e4ffe0ef          	jal	800007e0 <panic>

0000000080001996 <allocpid>:
{
    80001996:	1101                	addi	sp,sp,-32
    80001998:	ec06                	sd	ra,24(sp)
    8000199a:	e822                	sd	s0,16(sp)
    8000199c:	e426                	sd	s1,8(sp)
    8000199e:	e04a                	sd	s2,0(sp)
    800019a0:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    800019a2:	00011917          	auipc	s2,0x11
    800019a6:	a0690913          	addi	s2,s2,-1530 # 800123a8 <pid_lock>
    800019aa:	854a                	mv	a0,s2
    800019ac:	a22ff0ef          	jal	80000bce <acquire>
  pid = nextpid;
    800019b0:	00009797          	auipc	a5,0x9
    800019b4:	8a478793          	addi	a5,a5,-1884 # 8000a254 <nextpid>
    800019b8:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    800019ba:	0014871b          	addiw	a4,s1,1
    800019be:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    800019c0:	854a                	mv	a0,s2
    800019c2:	aa4ff0ef          	jal	80000c66 <release>
}
    800019c6:	8526                	mv	a0,s1
    800019c8:	60e2                	ld	ra,24(sp)
    800019ca:	6442                	ld	s0,16(sp)
    800019cc:	64a2                	ld	s1,8(sp)
    800019ce:	6902                	ld	s2,0(sp)
    800019d0:	6105                	addi	sp,sp,32
    800019d2:	8082                	ret

00000000800019d4 <calculate_weight>:
{
    800019d4:	1141                	addi	sp,sp,-16
    800019d6:	e422                	sd	s0,8(sp)
    800019d8:	0800                	addi	s0,sp,16
  if (nice == 0) {
    800019da:	c121                	beqz	a0,80001a1a <calculate_weight+0x46>
  if (nice > 0) {
    800019dc:	02a04163          	bgtz	a0,800019fe <calculate_weight+0x2a>
  for (int i = 0; i < -nice; i++) {
    800019e0:	40a007bb          	negw	a5,a0
    800019e4:	4701                	li	a4,0
  uint64 weight = CFS_NICE_0_WEIGHT;
    800019e6:	40000513          	li	a0,1024
    weight = (weight * 5) / 4;  // Multiply by 1.25 (multiply by 5/4)
    800019ea:	00251693          	slli	a3,a0,0x2
    800019ee:	9536                	add	a0,a0,a3
    800019f0:	8109                	srli	a0,a0,0x2
  for (int i = 0; i < -nice; i++) {
    800019f2:	2705                	addiw	a4,a4,1
    800019f4:	fef71be3          	bne	a4,a5,800019ea <calculate_weight+0x16>
}
    800019f8:	6422                	ld	s0,8(sp)
    800019fa:	0141                	addi	sp,sp,16
    800019fc:	8082                	ret
    for (int i = 0; i < nice; i++) {
    800019fe:	4701                	li	a4,0
    uint64 weight = CFS_NICE_0_WEIGHT;
    80001a00:	40000793          	li	a5,1024
      weight = (weight * 4) / 5;  // Divide by 1.25 (multiply by 4/5)
    80001a04:	4695                	li	a3,5
    80001a06:	078a                	slli	a5,a5,0x2
    80001a08:	02d7d7b3          	divu	a5,a5,a3
    for (int i = 0; i < nice; i++) {
    80001a0c:	2705                	addiw	a4,a4,1
    80001a0e:	fee51ce3          	bne	a0,a4,80001a06 <calculate_weight+0x32>
    return weight < 1 ? 1 : weight;  // Ensure minimum weight of 1
    80001a12:	853e                	mv	a0,a5
    80001a14:	f3f5                	bnez	a5,800019f8 <calculate_weight+0x24>
    80001a16:	4505                	li	a0,1
    80001a18:	b7c5                	j	800019f8 <calculate_weight+0x24>
    return CFS_NICE_0_WEIGHT;
    80001a1a:	40000513          	li	a0,1024
    80001a1e:	bfe9                	j	800019f8 <calculate_weight+0x24>

0000000080001a20 <update_vruntime>:
{
    80001a20:	1141                	addi	sp,sp,-16
    80001a22:	e422                	sd	s0,8(sp)
    80001a24:	0800                	addi	s0,sp,16
  if (p->weight > 0) {
    80001a26:	18053783          	ld	a5,384(a0)
    80001a2a:	cb89                	beqz	a5,80001a3c <update_vruntime+0x1c>
    p->vruntime += (ticks * CFS_NICE_0_WEIGHT) / p->weight;
    80001a2c:	05aa                	slli	a1,a1,0xa
    80001a2e:	02f5d5b3          	divu	a1,a1,a5
    80001a32:	17853783          	ld	a5,376(a0)
    80001a36:	97ae                	add	a5,a5,a1
    80001a38:	16f53c23          	sd	a5,376(a0)
}
    80001a3c:	6422                	ld	s0,8(sp)
    80001a3e:	0141                	addi	sp,sp,16
    80001a40:	8082                	ret

0000000080001a42 <calculate_time_slice>:
{
    80001a42:	1141                	addi	sp,sp,-16
    80001a44:	e422                	sd	s0,8(sp)
    80001a46:	0800                	addi	s0,sp,16
  int runnable_count = 0;
    80001a48:	4581                	li	a1,0
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a4a:	00011797          	auipc	a5,0x11
    80001a4e:	d8e78793          	addi	a5,a5,-626 # 800127d8 <proc>
    if(p->state == RUNNABLE || p->state == RUNNING) {
    80001a52:	4605                	li	a2,1
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a54:	00017697          	auipc	a3,0x17
    80001a58:	18468693          	addi	a3,a3,388 # 80018bd8 <tickslock>
    80001a5c:	a029                	j	80001a66 <calculate_time_slice+0x24>
    80001a5e:	19078793          	addi	a5,a5,400
    80001a62:	00d78863          	beq	a5,a3,80001a72 <calculate_time_slice+0x30>
    if(p->state == RUNNABLE || p->state == RUNNING) {
    80001a66:	4f98                	lw	a4,24(a5)
    80001a68:	3775                	addiw	a4,a4,-3
    80001a6a:	fee66ae3          	bltu	a2,a4,80001a5e <calculate_time_slice+0x1c>
      runnable_count++;
    80001a6e:	2585                	addiw	a1,a1,1
    80001a70:	b7fd                	j	80001a5e <calculate_time_slice+0x1c>
    return CFS_MIN_GRANULARITY;
    80001a72:	450d                	li	a0,3
  if (runnable_count == 0) {
    80001a74:	c989                	beqz	a1,80001a86 <calculate_time_slice+0x44>
  uint64 time_slice = CFS_TARGET_LATENCY / runnable_count;
    80001a76:	03000513          	li	a0,48
    80001a7a:	02b5453b          	divw	a0,a0,a1
  return time_slice < CFS_MIN_GRANULARITY ? CFS_MIN_GRANULARITY : time_slice;
    80001a7e:	478d                	li	a5,3
    80001a80:	00f57363          	bgeu	a0,a5,80001a86 <calculate_time_slice+0x44>
    80001a84:	450d                	li	a0,3
}
    80001a86:	6422                	ld	s0,8(sp)
    80001a88:	0141                	addi	sp,sp,16
    80001a8a:	8082                	ret

0000000080001a8c <proc_pagetable>:
{
    80001a8c:	1101                	addi	sp,sp,-32
    80001a8e:	ec06                	sd	ra,24(sp)
    80001a90:	e822                	sd	s0,16(sp)
    80001a92:	e426                	sd	s1,8(sp)
    80001a94:	e04a                	sd	s2,0(sp)
    80001a96:	1000                	addi	s0,sp,32
    80001a98:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001a9a:	efaff0ef          	jal	80001194 <uvmcreate>
    80001a9e:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001aa0:	cd05                	beqz	a0,80001ad8 <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001aa2:	4729                	li	a4,10
    80001aa4:	00004697          	auipc	a3,0x4
    80001aa8:	55c68693          	addi	a3,a3,1372 # 80006000 <_trampoline>
    80001aac:	6605                	lui	a2,0x1
    80001aae:	040005b7          	lui	a1,0x4000
    80001ab2:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001ab4:	05b2                	slli	a1,a1,0xc
    80001ab6:	d38ff0ef          	jal	80000fee <mappages>
    80001aba:	02054663          	bltz	a0,80001ae6 <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001abe:	4719                	li	a4,6
    80001ac0:	05893683          	ld	a3,88(s2)
    80001ac4:	6605                	lui	a2,0x1
    80001ac6:	020005b7          	lui	a1,0x2000
    80001aca:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001acc:	05b6                	slli	a1,a1,0xd
    80001ace:	8526                	mv	a0,s1
    80001ad0:	d1eff0ef          	jal	80000fee <mappages>
    80001ad4:	00054f63          	bltz	a0,80001af2 <proc_pagetable+0x66>
}
    80001ad8:	8526                	mv	a0,s1
    80001ada:	60e2                	ld	ra,24(sp)
    80001adc:	6442                	ld	s0,16(sp)
    80001ade:	64a2                	ld	s1,8(sp)
    80001ae0:	6902                	ld	s2,0(sp)
    80001ae2:	6105                	addi	sp,sp,32
    80001ae4:	8082                	ret
    uvmfree(pagetable, 0);
    80001ae6:	4581                	li	a1,0
    80001ae8:	8526                	mv	a0,s1
    80001aea:	8a5ff0ef          	jal	8000138e <uvmfree>
    return 0;
    80001aee:	4481                	li	s1,0
    80001af0:	b7e5                	j	80001ad8 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001af2:	4681                	li	a3,0
    80001af4:	4605                	li	a2,1
    80001af6:	040005b7          	lui	a1,0x4000
    80001afa:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001afc:	05b2                	slli	a1,a1,0xc
    80001afe:	8526                	mv	a0,s1
    80001b00:	ebaff0ef          	jal	800011ba <uvmunmap>
    uvmfree(pagetable, 0);
    80001b04:	4581                	li	a1,0
    80001b06:	8526                	mv	a0,s1
    80001b08:	887ff0ef          	jal	8000138e <uvmfree>
    return 0;
    80001b0c:	4481                	li	s1,0
    80001b0e:	b7e9                	j	80001ad8 <proc_pagetable+0x4c>

0000000080001b10 <proc_freepagetable>:
{
    80001b10:	1101                	addi	sp,sp,-32
    80001b12:	ec06                	sd	ra,24(sp)
    80001b14:	e822                	sd	s0,16(sp)
    80001b16:	e426                	sd	s1,8(sp)
    80001b18:	e04a                	sd	s2,0(sp)
    80001b1a:	1000                	addi	s0,sp,32
    80001b1c:	84aa                	mv	s1,a0
    80001b1e:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b20:	4681                	li	a3,0
    80001b22:	4605                	li	a2,1
    80001b24:	040005b7          	lui	a1,0x4000
    80001b28:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b2a:	05b2                	slli	a1,a1,0xc
    80001b2c:	e8eff0ef          	jal	800011ba <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001b30:	4681                	li	a3,0
    80001b32:	4605                	li	a2,1
    80001b34:	020005b7          	lui	a1,0x2000
    80001b38:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b3a:	05b6                	slli	a1,a1,0xd
    80001b3c:	8526                	mv	a0,s1
    80001b3e:	e7cff0ef          	jal	800011ba <uvmunmap>
  uvmfree(pagetable, sz);
    80001b42:	85ca                	mv	a1,s2
    80001b44:	8526                	mv	a0,s1
    80001b46:	849ff0ef          	jal	8000138e <uvmfree>
}
    80001b4a:	60e2                	ld	ra,24(sp)
    80001b4c:	6442                	ld	s0,16(sp)
    80001b4e:	64a2                	ld	s1,8(sp)
    80001b50:	6902                	ld	s2,0(sp)
    80001b52:	6105                	addi	sp,sp,32
    80001b54:	8082                	ret

0000000080001b56 <freeproc>:
{
    80001b56:	1101                	addi	sp,sp,-32
    80001b58:	ec06                	sd	ra,24(sp)
    80001b5a:	e822                	sd	s0,16(sp)
    80001b5c:	e426                	sd	s1,8(sp)
    80001b5e:	1000                	addi	s0,sp,32
    80001b60:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001b62:	6d28                	ld	a0,88(a0)
    80001b64:	c119                	beqz	a0,80001b6a <freeproc+0x14>
    kfree((void*)p->trapframe);
    80001b66:	eb7fe0ef          	jal	80000a1c <kfree>
  p->trapframe = 0;
    80001b6a:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001b6e:	68a8                	ld	a0,80(s1)
    80001b70:	c501                	beqz	a0,80001b78 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001b72:	64ac                	ld	a1,72(s1)
    80001b74:	f9dff0ef          	jal	80001b10 <proc_freepagetable>
  p->pagetable = 0;
    80001b78:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001b7c:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001b80:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80001b84:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80001b88:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001b8c:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001b90:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001b94:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001b98:	0004ac23          	sw	zero,24(s1)
}
    80001b9c:	60e2                	ld	ra,24(sp)
    80001b9e:	6442                	ld	s0,16(sp)
    80001ba0:	64a2                	ld	s1,8(sp)
    80001ba2:	6105                	addi	sp,sp,32
    80001ba4:	8082                	ret

0000000080001ba6 <allocproc>:
{
    80001ba6:	1101                	addi	sp,sp,-32
    80001ba8:	ec06                	sd	ra,24(sp)
    80001baa:	e822                	sd	s0,16(sp)
    80001bac:	e426                	sd	s1,8(sp)
    80001bae:	e04a                	sd	s2,0(sp)
    80001bb0:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001bb2:	00011497          	auipc	s1,0x11
    80001bb6:	c2648493          	addi	s1,s1,-986 # 800127d8 <proc>
    80001bba:	00017917          	auipc	s2,0x17
    80001bbe:	01e90913          	addi	s2,s2,30 # 80018bd8 <tickslock>
    acquire(&p->lock);
    80001bc2:	8526                	mv	a0,s1
    80001bc4:	80aff0ef          	jal	80000bce <acquire>
    if(p->state == UNUSED) {
    80001bc8:	4c9c                	lw	a5,24(s1)
    80001bca:	cb91                	beqz	a5,80001bde <allocproc+0x38>
      release(&p->lock);
    80001bcc:	8526                	mv	a0,s1
    80001bce:	898ff0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001bd2:	19048493          	addi	s1,s1,400
    80001bd6:	ff2496e3          	bne	s1,s2,80001bc2 <allocproc+0x1c>
  return 0;
    80001bda:	4481                	li	s1,0
    80001bdc:	a8ad                	j	80001c56 <allocproc+0xb0>
  p->pid = allocpid();
    80001bde:	db9ff0ef          	jal	80001996 <allocpid>
    80001be2:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001be4:	4785                	li	a5,1
    80001be6:	cc9c                	sw	a5,24(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001be8:	f17fe0ef          	jal	80000afe <kalloc>
    80001bec:	892a                	mv	s2,a0
    80001bee:	eca8                	sd	a0,88(s1)
    80001bf0:	c935                	beqz	a0,80001c64 <allocproc+0xbe>
  p->pagetable = proc_pagetable(p);
    80001bf2:	8526                	mv	a0,s1
    80001bf4:	e99ff0ef          	jal	80001a8c <proc_pagetable>
    80001bf8:	892a                	mv	s2,a0
    80001bfa:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001bfc:	cd25                	beqz	a0,80001c74 <allocproc+0xce>
  memset(&p->context, 0, sizeof(p->context));
    80001bfe:	07000613          	li	a2,112
    80001c02:	4581                	li	a1,0
    80001c04:	06048513          	addi	a0,s1,96
    80001c08:	89aff0ef          	jal	80000ca2 <memset>
  p->context.ra = (uint64)forkret;
    80001c0c:	00000797          	auipc	a5,0x0
    80001c10:	cf278793          	addi	a5,a5,-782 # 800018fe <forkret>
    80001c14:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001c16:	60bc                	ld	a5,64(s1)
    80001c18:	6705                	lui	a4,0x1
    80001c1a:	97ba                	add	a5,a5,a4
    80001c1c:	f4bc                	sd	a5,104(s1)
  acquire(&tickslock);
    80001c1e:	00017517          	auipc	a0,0x17
    80001c22:	fba50513          	addi	a0,a0,-70 # 80018bd8 <tickslock>
    80001c26:	fa9fe0ef          	jal	80000bce <acquire>
  p->ctime = ticks;
    80001c2a:	00008797          	auipc	a5,0x8
    80001c2e:	67e7e783          	lwu	a5,1662(a5) # 8000a2a8 <ticks>
    80001c32:	16f4b423          	sd	a5,360(s1)
  release(&tickslock);
    80001c36:	00017517          	auipc	a0,0x17
    80001c3a:	fa250513          	addi	a0,a0,-94 # 80018bd8 <tickslock>
    80001c3e:	828ff0ef          	jal	80000c66 <release>
  p->nice = 0;                           // Default nice value
    80001c42:	1604a823          	sw	zero,368(s1)
  p->weight = calculate_weight(p->nice); // Calculate weight based on nice
    80001c46:	40000793          	li	a5,1024
    80001c4a:	18f4b023          	sd	a5,384(s1)
  p->vruntime = 0;                       // Start with 0 virtual runtime
    80001c4e:	1604bc23          	sd	zero,376(s1)
  p->time_slice = 0;                     // Will be calculated dynamically
    80001c52:	1804b423          	sd	zero,392(s1)
}
    80001c56:	8526                	mv	a0,s1
    80001c58:	60e2                	ld	ra,24(sp)
    80001c5a:	6442                	ld	s0,16(sp)
    80001c5c:	64a2                	ld	s1,8(sp)
    80001c5e:	6902                	ld	s2,0(sp)
    80001c60:	6105                	addi	sp,sp,32
    80001c62:	8082                	ret
    freeproc(p);
    80001c64:	8526                	mv	a0,s1
    80001c66:	ef1ff0ef          	jal	80001b56 <freeproc>
    release(&p->lock);
    80001c6a:	8526                	mv	a0,s1
    80001c6c:	ffbfe0ef          	jal	80000c66 <release>
    return 0;
    80001c70:	84ca                	mv	s1,s2
    80001c72:	b7d5                	j	80001c56 <allocproc+0xb0>
    freeproc(p);
    80001c74:	8526                	mv	a0,s1
    80001c76:	ee1ff0ef          	jal	80001b56 <freeproc>
    release(&p->lock);
    80001c7a:	8526                	mv	a0,s1
    80001c7c:	febfe0ef          	jal	80000c66 <release>
    return 0;
    80001c80:	84ca                	mv	s1,s2
    80001c82:	bfd1                	j	80001c56 <allocproc+0xb0>

0000000080001c84 <userinit>:
{
    80001c84:	1101                	addi	sp,sp,-32
    80001c86:	ec06                	sd	ra,24(sp)
    80001c88:	e822                	sd	s0,16(sp)
    80001c8a:	e426                	sd	s1,8(sp)
    80001c8c:	1000                	addi	s0,sp,32
  p = allocproc();
    80001c8e:	f19ff0ef          	jal	80001ba6 <allocproc>
    80001c92:	84aa                	mv	s1,a0
  initproc = p;
    80001c94:	00008797          	auipc	a5,0x8
    80001c98:	60a7b623          	sd	a0,1548(a5) # 8000a2a0 <initproc>
  p->cwd = namei("/");
    80001c9c:	00005517          	auipc	a0,0x5
    80001ca0:	4f450513          	addi	a0,a0,1268 # 80007190 <etext+0x190>
    80001ca4:	745010ef          	jal	80003be8 <namei>
    80001ca8:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001cac:	478d                	li	a5,3
    80001cae:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001cb0:	8526                	mv	a0,s1
    80001cb2:	fb5fe0ef          	jal	80000c66 <release>
}
    80001cb6:	60e2                	ld	ra,24(sp)
    80001cb8:	6442                	ld	s0,16(sp)
    80001cba:	64a2                	ld	s1,8(sp)
    80001cbc:	6105                	addi	sp,sp,32
    80001cbe:	8082                	ret

0000000080001cc0 <growproc>:
{
    80001cc0:	1101                	addi	sp,sp,-32
    80001cc2:	ec06                	sd	ra,24(sp)
    80001cc4:	e822                	sd	s0,16(sp)
    80001cc6:	e426                	sd	s1,8(sp)
    80001cc8:	e04a                	sd	s2,0(sp)
    80001cca:	1000                	addi	s0,sp,32
    80001ccc:	892a                	mv	s2,a0
  struct proc *p = myproc();
    80001cce:	c01ff0ef          	jal	800018ce <myproc>
    80001cd2:	84aa                	mv	s1,a0
  sz = p->sz;
    80001cd4:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001cd6:	01204c63          	bgtz	s2,80001cee <growproc+0x2e>
  } else if(n < 0){
    80001cda:	02094463          	bltz	s2,80001d02 <growproc+0x42>
  p->sz = sz;
    80001cde:	e4ac                	sd	a1,72(s1)
  return 0;
    80001ce0:	4501                	li	a0,0
}
    80001ce2:	60e2                	ld	ra,24(sp)
    80001ce4:	6442                	ld	s0,16(sp)
    80001ce6:	64a2                	ld	s1,8(sp)
    80001ce8:	6902                	ld	s2,0(sp)
    80001cea:	6105                	addi	sp,sp,32
    80001cec:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001cee:	4691                	li	a3,4
    80001cf0:	00b90633          	add	a2,s2,a1
    80001cf4:	6928                	ld	a0,80(a0)
    80001cf6:	d92ff0ef          	jal	80001288 <uvmalloc>
    80001cfa:	85aa                	mv	a1,a0
    80001cfc:	f16d                	bnez	a0,80001cde <growproc+0x1e>
      return -1;
    80001cfe:	557d                	li	a0,-1
    80001d00:	b7cd                	j	80001ce2 <growproc+0x22>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001d02:	00b90633          	add	a2,s2,a1
    80001d06:	6928                	ld	a0,80(a0)
    80001d08:	d3cff0ef          	jal	80001244 <uvmdealloc>
    80001d0c:	85aa                	mv	a1,a0
    80001d0e:	bfc1                	j	80001cde <growproc+0x1e>

0000000080001d10 <kfork>:
{
    80001d10:	7139                	addi	sp,sp,-64
    80001d12:	fc06                	sd	ra,56(sp)
    80001d14:	f822                	sd	s0,48(sp)
    80001d16:	f04a                	sd	s2,32(sp)
    80001d18:	e456                	sd	s5,8(sp)
    80001d1a:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001d1c:	bb3ff0ef          	jal	800018ce <myproc>
    80001d20:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80001d22:	e85ff0ef          	jal	80001ba6 <allocproc>
    80001d26:	0e050a63          	beqz	a0,80001e1a <kfork+0x10a>
    80001d2a:	e852                	sd	s4,16(sp)
    80001d2c:	8a2a                	mv	s4,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001d2e:	048ab603          	ld	a2,72(s5)
    80001d32:	692c                	ld	a1,80(a0)
    80001d34:	050ab503          	ld	a0,80(s5)
    80001d38:	e88ff0ef          	jal	800013c0 <uvmcopy>
    80001d3c:	04054a63          	bltz	a0,80001d90 <kfork+0x80>
    80001d40:	f426                	sd	s1,40(sp)
    80001d42:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001d44:	048ab783          	ld	a5,72(s5)
    80001d48:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001d4c:	058ab683          	ld	a3,88(s5)
    80001d50:	87b6                	mv	a5,a3
    80001d52:	058a3703          	ld	a4,88(s4)
    80001d56:	12068693          	addi	a3,a3,288
    80001d5a:	0007b803          	ld	a6,0(a5)
    80001d5e:	6788                	ld	a0,8(a5)
    80001d60:	6b8c                	ld	a1,16(a5)
    80001d62:	6f90                	ld	a2,24(a5)
    80001d64:	01073023          	sd	a6,0(a4) # 1000 <_entry-0x7ffff000>
    80001d68:	e708                	sd	a0,8(a4)
    80001d6a:	eb0c                	sd	a1,16(a4)
    80001d6c:	ef10                	sd	a2,24(a4)
    80001d6e:	02078793          	addi	a5,a5,32
    80001d72:	02070713          	addi	a4,a4,32
    80001d76:	fed792e3          	bne	a5,a3,80001d5a <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001d7a:	058a3783          	ld	a5,88(s4)
    80001d7e:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001d82:	0d0a8493          	addi	s1,s5,208
    80001d86:	0d0a0913          	addi	s2,s4,208
    80001d8a:	150a8993          	addi	s3,s5,336
    80001d8e:	a831                	j	80001daa <kfork+0x9a>
    freeproc(np);
    80001d90:	8552                	mv	a0,s4
    80001d92:	dc5ff0ef          	jal	80001b56 <freeproc>
    release(&np->lock);
    80001d96:	8552                	mv	a0,s4
    80001d98:	ecffe0ef          	jal	80000c66 <release>
    return -1;
    80001d9c:	597d                	li	s2,-1
    80001d9e:	6a42                	ld	s4,16(sp)
    80001da0:	a0b5                	j	80001e0c <kfork+0xfc>
  for(i = 0; i < NOFILE; i++)
    80001da2:	04a1                	addi	s1,s1,8
    80001da4:	0921                	addi	s2,s2,8
    80001da6:	01348963          	beq	s1,s3,80001db8 <kfork+0xa8>
    if(p->ofile[i])
    80001daa:	6088                	ld	a0,0(s1)
    80001dac:	d97d                	beqz	a0,80001da2 <kfork+0x92>
      np->ofile[i] = filedup(p->ofile[i]);
    80001dae:	3f2020ef          	jal	800041a0 <filedup>
    80001db2:	00a93023          	sd	a0,0(s2)
    80001db6:	b7f5                	j	80001da2 <kfork+0x92>
  np->cwd = idup(p->cwd);
    80001db8:	150ab503          	ld	a0,336(s5)
    80001dbc:	5e0010ef          	jal	8000339c <idup>
    80001dc0:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001dc4:	4641                	li	a2,16
    80001dc6:	158a8593          	addi	a1,s5,344
    80001dca:	158a0513          	addi	a0,s4,344
    80001dce:	812ff0ef          	jal	80000de0 <safestrcpy>
  pid = np->pid;
    80001dd2:	030a2903          	lw	s2,48(s4)
  release(&np->lock);
    80001dd6:	8552                	mv	a0,s4
    80001dd8:	e8ffe0ef          	jal	80000c66 <release>
  acquire(&wait_lock);
    80001ddc:	00010497          	auipc	s1,0x10
    80001de0:	5e448493          	addi	s1,s1,1508 # 800123c0 <wait_lock>
    80001de4:	8526                	mv	a0,s1
    80001de6:	de9fe0ef          	jal	80000bce <acquire>
  np->parent = p;
    80001dea:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001dee:	8526                	mv	a0,s1
    80001df0:	e77fe0ef          	jal	80000c66 <release>
  acquire(&np->lock);
    80001df4:	8552                	mv	a0,s4
    80001df6:	dd9fe0ef          	jal	80000bce <acquire>
  np->state = RUNNABLE;
    80001dfa:	478d                	li	a5,3
    80001dfc:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001e00:	8552                	mv	a0,s4
    80001e02:	e65fe0ef          	jal	80000c66 <release>
  return pid;
    80001e06:	74a2                	ld	s1,40(sp)
    80001e08:	69e2                	ld	s3,24(sp)
    80001e0a:	6a42                	ld	s4,16(sp)
}
    80001e0c:	854a                	mv	a0,s2
    80001e0e:	70e2                	ld	ra,56(sp)
    80001e10:	7442                	ld	s0,48(sp)
    80001e12:	7902                	ld	s2,32(sp)
    80001e14:	6aa2                	ld	s5,8(sp)
    80001e16:	6121                	addi	sp,sp,64
    80001e18:	8082                	ret
    return -1;
    80001e1a:	597d                	li	s2,-1
    80001e1c:	bfc5                	j	80001e0c <kfork+0xfc>

0000000080001e1e <scheduler>:
{
    80001e1e:	711d                	addi	sp,sp,-96
    80001e20:	ec86                	sd	ra,88(sp)
    80001e22:	e8a2                	sd	s0,80(sp)
    80001e24:	e4a6                	sd	s1,72(sp)
    80001e26:	e0ca                	sd	s2,64(sp)
    80001e28:	fc4e                	sd	s3,56(sp)
    80001e2a:	f852                	sd	s4,48(sp)
    80001e2c:	f456                	sd	s5,40(sp)
    80001e2e:	f05a                	sd	s6,32(sp)
    80001e30:	ec5e                	sd	s7,24(sp)
    80001e32:	e862                	sd	s8,16(sp)
    80001e34:	e466                	sd	s9,8(sp)
    80001e36:	e06a                	sd	s10,0(sp)
    80001e38:	1080                	addi	s0,sp,96
    80001e3a:	8792                	mv	a5,tp
  int id = r_tp();
    80001e3c:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001e3e:	00779c93          	slli	s9,a5,0x7
    80001e42:	00010717          	auipc	a4,0x10
    80001e46:	56670713          	addi	a4,a4,1382 # 800123a8 <pid_lock>
    80001e4a:	9766                	add	a4,a4,s9
    80001e4c:	02073823          	sd	zero,48(a4)
      swtch(&c->context, &p->context);
    80001e50:	00010717          	auipc	a4,0x10
    80001e54:	59070713          	addi	a4,a4,1424 # 800123e0 <cpus+0x8>
    80001e58:	9cba                	add	s9,s9,a4
    uint64 min_vruntime = 0;
    80001e5a:	4b01                	li	s6,0
      if(p->state == RUNNABLE) {
    80001e5c:	4a0d                	li	s4,3
    for(p = proc; p < &proc[NPROC]; p++) {
    80001e5e:	00017997          	auipc	s3,0x17
    80001e62:	d7a98993          	addi	s3,s3,-646 # 80018bd8 <tickslock>
      p->state = RUNNING;
    80001e66:	4d11                	li	s10,4
      c->proc = p;
    80001e68:	079e                	slli	a5,a5,0x7
    80001e6a:	00010b97          	auipc	s7,0x10
    80001e6e:	53eb8b93          	addi	s7,s7,1342 # 800123a8 <pid_lock>
    80001e72:	9bbe                	add	s7,s7,a5
      start_ticks = ticks;
    80001e74:	00008c17          	auipc	s8,0x8
    80001e78:	434c0c13          	addi	s8,s8,1076 # 8000a2a8 <ticks>
    80001e7c:	a07d                	j	80001f2a <scheduler+0x10c>
          release(&p->lock);
    80001e7e:	8526                	mv	a0,s1
    80001e80:	de7fe0ef          	jal	80000c66 <release>
    80001e84:	a021                	j	80001e8c <scheduler+0x6e>
        release(&p->lock);
    80001e86:	8526                	mv	a0,s1
    80001e88:	ddffe0ef          	jal	80000c66 <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001e8c:	19048493          	addi	s1,s1,400
    80001e90:	03348563          	beq	s1,s3,80001eba <scheduler+0x9c>
      acquire(&p->lock);
    80001e94:	8526                	mv	a0,s1
    80001e96:	d39fe0ef          	jal	80000bce <acquire>
      if(p->state == RUNNABLE) {
    80001e9a:	4c9c                	lw	a5,24(s1)
    80001e9c:	ff4795e3          	bne	a5,s4,80001e86 <scheduler+0x68>
        if(best_proc == 0 || p->vruntime < min_vruntime) {
    80001ea0:	00090963          	beqz	s2,80001eb2 <scheduler+0x94>
    80001ea4:	1784b783          	ld	a5,376(s1)
    80001ea8:	fd57fbe3          	bgeu	a5,s5,80001e7e <scheduler+0x60>
            release(&best_proc->lock);
    80001eac:	854a                	mv	a0,s2
    80001eae:	db9fe0ef          	jal	80000c66 <release>
          min_vruntime = p->vruntime;
    80001eb2:	1784ba83          	ld	s5,376(s1)
          best_proc = p;
    80001eb6:	8926                	mv	s2,s1
          min_vruntime = p->vruntime;
    80001eb8:	bfd1                	j	80001e8c <scheduler+0x6e>
    if(best_proc != 0) {
    80001eba:	08090a63          	beqz	s2,80001f4e <scheduler+0x130>
      p->time_slice = calculate_time_slice();
    80001ebe:	b85ff0ef          	jal	80001a42 <calculate_time_slice>
    80001ec2:	18a93423          	sd	a0,392(s2)
      p->state = RUNNING;
    80001ec6:	01a92c23          	sw	s10,24(s2)
      c->proc = p;
    80001eca:	032bb823          	sd	s2,48(s7)
      acquire(&tickslock);
    80001ece:	00017517          	auipc	a0,0x17
    80001ed2:	d0a50513          	addi	a0,a0,-758 # 80018bd8 <tickslock>
    80001ed6:	cf9fe0ef          	jal	80000bce <acquire>
      start_ticks = ticks;
    80001eda:	000c6483          	lwu	s1,0(s8)
      release(&tickslock);
    80001ede:	00017517          	auipc	a0,0x17
    80001ee2:	cfa50513          	addi	a0,a0,-774 # 80018bd8 <tickslock>
    80001ee6:	d81fe0ef          	jal	80000c66 <release>
      swtch(&c->context, &p->context);
    80001eea:	06090593          	addi	a1,s2,96
    80001eee:	8566                	mv	a0,s9
    80001ef0:	5ec000ef          	jal	800024dc <swtch>
      acquire(&tickslock);
    80001ef4:	00017517          	auipc	a0,0x17
    80001ef8:	ce450513          	addi	a0,a0,-796 # 80018bd8 <tickslock>
    80001efc:	cd3fe0ef          	jal	80000bce <acquire>
      end_ticks = ticks;
    80001f00:	000c6a83          	lwu	s5,0(s8)
      release(&tickslock);
    80001f04:	00017517          	auipc	a0,0x17
    80001f08:	cd450513          	addi	a0,a0,-812 # 80018bd8 <tickslock>
    80001f0c:	d5bfe0ef          	jal	80000c66 <release>
      uint64 elapsed = end_ticks > start_ticks ? end_ticks - start_ticks : 1;
    80001f10:	4585                	li	a1,1
    80001f12:	0154f463          	bgeu	s1,s5,80001f1a <scheduler+0xfc>
    80001f16:	409a85b3          	sub	a1,s5,s1
      update_vruntime(p, elapsed);
    80001f1a:	854a                	mv	a0,s2
    80001f1c:	b05ff0ef          	jal	80001a20 <update_vruntime>
      c->proc = 0;
    80001f20:	020bb823          	sd	zero,48(s7)
      release(&p->lock);
    80001f24:	854a                	mv	a0,s2
    80001f26:	d41fe0ef          	jal	80000c66 <release>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001f2a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001f2e:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001f32:	10079073          	csrw	sstatus,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001f36:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80001f3a:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001f3c:	10079073          	csrw	sstatus,a5
    uint64 min_vruntime = 0;
    80001f40:	8ada                	mv	s5,s6
    struct proc *best_proc = 0;
    80001f42:	895a                	mv	s2,s6
    for(p = proc; p < &proc[NPROC]; p++) {
    80001f44:	00011497          	auipc	s1,0x11
    80001f48:	89448493          	addi	s1,s1,-1900 # 800127d8 <proc>
    80001f4c:	b7a1                	j	80001e94 <scheduler+0x76>
      asm volatile("wfi");
    80001f4e:	10500073          	wfi
    80001f52:	bfe1                	j	80001f2a <scheduler+0x10c>

0000000080001f54 <sched>:
{
    80001f54:	7179                	addi	sp,sp,-48
    80001f56:	f406                	sd	ra,40(sp)
    80001f58:	f022                	sd	s0,32(sp)
    80001f5a:	ec26                	sd	s1,24(sp)
    80001f5c:	e84a                	sd	s2,16(sp)
    80001f5e:	e44e                	sd	s3,8(sp)
    80001f60:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001f62:	96dff0ef          	jal	800018ce <myproc>
    80001f66:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001f68:	bfdfe0ef          	jal	80000b64 <holding>
    80001f6c:	c92d                	beqz	a0,80001fde <sched+0x8a>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001f6e:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80001f70:	2781                	sext.w	a5,a5
    80001f72:	079e                	slli	a5,a5,0x7
    80001f74:	00010717          	auipc	a4,0x10
    80001f78:	43470713          	addi	a4,a4,1076 # 800123a8 <pid_lock>
    80001f7c:	97ba                	add	a5,a5,a4
    80001f7e:	0a87a703          	lw	a4,168(a5)
    80001f82:	4785                	li	a5,1
    80001f84:	06f71363          	bne	a4,a5,80001fea <sched+0x96>
  if(p->state == RUNNING)
    80001f88:	4c98                	lw	a4,24(s1)
    80001f8a:	4791                	li	a5,4
    80001f8c:	06f70563          	beq	a4,a5,80001ff6 <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001f90:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001f94:	8b89                	andi	a5,a5,2
  if(intr_get())
    80001f96:	e7b5                	bnez	a5,80002002 <sched+0xae>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001f98:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001f9a:	00010917          	auipc	s2,0x10
    80001f9e:	40e90913          	addi	s2,s2,1038 # 800123a8 <pid_lock>
    80001fa2:	2781                	sext.w	a5,a5
    80001fa4:	079e                	slli	a5,a5,0x7
    80001fa6:	97ca                	add	a5,a5,s2
    80001fa8:	0ac7a983          	lw	s3,172(a5)
    80001fac:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001fae:	2781                	sext.w	a5,a5
    80001fb0:	079e                	slli	a5,a5,0x7
    80001fb2:	00010597          	auipc	a1,0x10
    80001fb6:	42e58593          	addi	a1,a1,1070 # 800123e0 <cpus+0x8>
    80001fba:	95be                	add	a1,a1,a5
    80001fbc:	06048513          	addi	a0,s1,96
    80001fc0:	51c000ef          	jal	800024dc <swtch>
    80001fc4:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001fc6:	2781                	sext.w	a5,a5
    80001fc8:	079e                	slli	a5,a5,0x7
    80001fca:	993e                	add	s2,s2,a5
    80001fcc:	0b392623          	sw	s3,172(s2)
}
    80001fd0:	70a2                	ld	ra,40(sp)
    80001fd2:	7402                	ld	s0,32(sp)
    80001fd4:	64e2                	ld	s1,24(sp)
    80001fd6:	6942                	ld	s2,16(sp)
    80001fd8:	69a2                	ld	s3,8(sp)
    80001fda:	6145                	addi	sp,sp,48
    80001fdc:	8082                	ret
    panic("sched p->lock");
    80001fde:	00005517          	auipc	a0,0x5
    80001fe2:	1ba50513          	addi	a0,a0,442 # 80007198 <etext+0x198>
    80001fe6:	ffafe0ef          	jal	800007e0 <panic>
    panic("sched locks");
    80001fea:	00005517          	auipc	a0,0x5
    80001fee:	1be50513          	addi	a0,a0,446 # 800071a8 <etext+0x1a8>
    80001ff2:	feefe0ef          	jal	800007e0 <panic>
    panic("sched RUNNING");
    80001ff6:	00005517          	auipc	a0,0x5
    80001ffa:	1c250513          	addi	a0,a0,450 # 800071b8 <etext+0x1b8>
    80001ffe:	fe2fe0ef          	jal	800007e0 <panic>
    panic("sched interruptible");
    80002002:	00005517          	auipc	a0,0x5
    80002006:	1c650513          	addi	a0,a0,454 # 800071c8 <etext+0x1c8>
    8000200a:	fd6fe0ef          	jal	800007e0 <panic>

000000008000200e <yield>:
{
    8000200e:	1101                	addi	sp,sp,-32
    80002010:	ec06                	sd	ra,24(sp)
    80002012:	e822                	sd	s0,16(sp)
    80002014:	e426                	sd	s1,8(sp)
    80002016:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80002018:	8b7ff0ef          	jal	800018ce <myproc>
    8000201c:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000201e:	bb1fe0ef          	jal	80000bce <acquire>
  p->state = RUNNABLE;
    80002022:	478d                	li	a5,3
    80002024:	cc9c                	sw	a5,24(s1)
  sched();
    80002026:	f2fff0ef          	jal	80001f54 <sched>
  release(&p->lock);
    8000202a:	8526                	mv	a0,s1
    8000202c:	c3bfe0ef          	jal	80000c66 <release>
}
    80002030:	60e2                	ld	ra,24(sp)
    80002032:	6442                	ld	s0,16(sp)
    80002034:	64a2                	ld	s1,8(sp)
    80002036:	6105                	addi	sp,sp,32
    80002038:	8082                	ret

000000008000203a <sleep>:

// Sleep on channel chan, releasing condition lock lk.
// Re-acquires lk when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    8000203a:	7179                	addi	sp,sp,-48
    8000203c:	f406                	sd	ra,40(sp)
    8000203e:	f022                	sd	s0,32(sp)
    80002040:	ec26                	sd	s1,24(sp)
    80002042:	e84a                	sd	s2,16(sp)
    80002044:	e44e                	sd	s3,8(sp)
    80002046:	1800                	addi	s0,sp,48
    80002048:	89aa                	mv	s3,a0
    8000204a:	892e                	mv	s2,a1
  struct proc *p = myproc();
    8000204c:	883ff0ef          	jal	800018ce <myproc>
    80002050:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    80002052:	b7dfe0ef          	jal	80000bce <acquire>
  release(lk);
    80002056:	854a                	mv	a0,s2
    80002058:	c0ffe0ef          	jal	80000c66 <release>

  // Go to sleep.
  p->chan = chan;
    8000205c:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80002060:	4789                	li	a5,2
    80002062:	cc9c                	sw	a5,24(s1)

  sched();
    80002064:	ef1ff0ef          	jal	80001f54 <sched>

  // Tidy up.
  p->chan = 0;
    80002068:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    8000206c:	8526                	mv	a0,s1
    8000206e:	bf9fe0ef          	jal	80000c66 <release>
  acquire(lk);
    80002072:	854a                	mv	a0,s2
    80002074:	b5bfe0ef          	jal	80000bce <acquire>
}
    80002078:	70a2                	ld	ra,40(sp)
    8000207a:	7402                	ld	s0,32(sp)
    8000207c:	64e2                	ld	s1,24(sp)
    8000207e:	6942                	ld	s2,16(sp)
    80002080:	69a2                	ld	s3,8(sp)
    80002082:	6145                	addi	sp,sp,48
    80002084:	8082                	ret

0000000080002086 <wakeup>:

// Wake up all processes sleeping on channel chan.
// Caller should hold the condition lock.
void
wakeup(void *chan)
{
    80002086:	7139                	addi	sp,sp,-64
    80002088:	fc06                	sd	ra,56(sp)
    8000208a:	f822                	sd	s0,48(sp)
    8000208c:	f426                	sd	s1,40(sp)
    8000208e:	f04a                	sd	s2,32(sp)
    80002090:	ec4e                	sd	s3,24(sp)
    80002092:	e852                	sd	s4,16(sp)
    80002094:	e456                	sd	s5,8(sp)
    80002096:	0080                	addi	s0,sp,64
    80002098:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    8000209a:	00010497          	auipc	s1,0x10
    8000209e:	73e48493          	addi	s1,s1,1854 # 800127d8 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    800020a2:	4989                	li	s3,2
        p->state = RUNNABLE;
    800020a4:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    800020a6:	00017917          	auipc	s2,0x17
    800020aa:	b3290913          	addi	s2,s2,-1230 # 80018bd8 <tickslock>
    800020ae:	a801                	j	800020be <wakeup+0x38>
      }
      release(&p->lock);
    800020b0:	8526                	mv	a0,s1
    800020b2:	bb5fe0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    800020b6:	19048493          	addi	s1,s1,400
    800020ba:	03248263          	beq	s1,s2,800020de <wakeup+0x58>
    if(p != myproc()){
    800020be:	811ff0ef          	jal	800018ce <myproc>
    800020c2:	fea48ae3          	beq	s1,a0,800020b6 <wakeup+0x30>
      acquire(&p->lock);
    800020c6:	8526                	mv	a0,s1
    800020c8:	b07fe0ef          	jal	80000bce <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    800020cc:	4c9c                	lw	a5,24(s1)
    800020ce:	ff3791e3          	bne	a5,s3,800020b0 <wakeup+0x2a>
    800020d2:	709c                	ld	a5,32(s1)
    800020d4:	fd479ee3          	bne	a5,s4,800020b0 <wakeup+0x2a>
        p->state = RUNNABLE;
    800020d8:	0154ac23          	sw	s5,24(s1)
    800020dc:	bfd1                	j	800020b0 <wakeup+0x2a>
    }
  }
}
    800020de:	70e2                	ld	ra,56(sp)
    800020e0:	7442                	ld	s0,48(sp)
    800020e2:	74a2                	ld	s1,40(sp)
    800020e4:	7902                	ld	s2,32(sp)
    800020e6:	69e2                	ld	s3,24(sp)
    800020e8:	6a42                	ld	s4,16(sp)
    800020ea:	6aa2                	ld	s5,8(sp)
    800020ec:	6121                	addi	sp,sp,64
    800020ee:	8082                	ret

00000000800020f0 <reparent>:
{
    800020f0:	7179                	addi	sp,sp,-48
    800020f2:	f406                	sd	ra,40(sp)
    800020f4:	f022                	sd	s0,32(sp)
    800020f6:	ec26                	sd	s1,24(sp)
    800020f8:	e84a                	sd	s2,16(sp)
    800020fa:	e44e                	sd	s3,8(sp)
    800020fc:	e052                	sd	s4,0(sp)
    800020fe:	1800                	addi	s0,sp,48
    80002100:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80002102:	00010497          	auipc	s1,0x10
    80002106:	6d648493          	addi	s1,s1,1750 # 800127d8 <proc>
      pp->parent = initproc;
    8000210a:	00008a17          	auipc	s4,0x8
    8000210e:	196a0a13          	addi	s4,s4,406 # 8000a2a0 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80002112:	00017997          	auipc	s3,0x17
    80002116:	ac698993          	addi	s3,s3,-1338 # 80018bd8 <tickslock>
    8000211a:	a029                	j	80002124 <reparent+0x34>
    8000211c:	19048493          	addi	s1,s1,400
    80002120:	01348b63          	beq	s1,s3,80002136 <reparent+0x46>
    if(pp->parent == p){
    80002124:	7c9c                	ld	a5,56(s1)
    80002126:	ff279be3          	bne	a5,s2,8000211c <reparent+0x2c>
      pp->parent = initproc;
    8000212a:	000a3503          	ld	a0,0(s4)
    8000212e:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    80002130:	f57ff0ef          	jal	80002086 <wakeup>
    80002134:	b7e5                	j	8000211c <reparent+0x2c>
}
    80002136:	70a2                	ld	ra,40(sp)
    80002138:	7402                	ld	s0,32(sp)
    8000213a:	64e2                	ld	s1,24(sp)
    8000213c:	6942                	ld	s2,16(sp)
    8000213e:	69a2                	ld	s3,8(sp)
    80002140:	6a02                	ld	s4,0(sp)
    80002142:	6145                	addi	sp,sp,48
    80002144:	8082                	ret

0000000080002146 <kexit>:
{
    80002146:	7179                	addi	sp,sp,-48
    80002148:	f406                	sd	ra,40(sp)
    8000214a:	f022                	sd	s0,32(sp)
    8000214c:	ec26                	sd	s1,24(sp)
    8000214e:	e84a                	sd	s2,16(sp)
    80002150:	e44e                	sd	s3,8(sp)
    80002152:	e052                	sd	s4,0(sp)
    80002154:	1800                	addi	s0,sp,48
    80002156:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80002158:	f76ff0ef          	jal	800018ce <myproc>
    8000215c:	89aa                	mv	s3,a0
  if(p == initproc)
    8000215e:	00008797          	auipc	a5,0x8
    80002162:	1427b783          	ld	a5,322(a5) # 8000a2a0 <initproc>
    80002166:	0d050493          	addi	s1,a0,208
    8000216a:	15050913          	addi	s2,a0,336
    8000216e:	00a79f63          	bne	a5,a0,8000218c <kexit+0x46>
    panic("init exiting");
    80002172:	00005517          	auipc	a0,0x5
    80002176:	06e50513          	addi	a0,a0,110 # 800071e0 <etext+0x1e0>
    8000217a:	e66fe0ef          	jal	800007e0 <panic>
      fileclose(f);
    8000217e:	068020ef          	jal	800041e6 <fileclose>
      p->ofile[fd] = 0;
    80002182:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    80002186:	04a1                	addi	s1,s1,8
    80002188:	01248563          	beq	s1,s2,80002192 <kexit+0x4c>
    if(p->ofile[fd]){
    8000218c:	6088                	ld	a0,0(s1)
    8000218e:	f965                	bnez	a0,8000217e <kexit+0x38>
    80002190:	bfdd                	j	80002186 <kexit+0x40>
  begin_op();
    80002192:	42b010ef          	jal	80003dbc <begin_op>
  iput(p->cwd);
    80002196:	1509b503          	ld	a0,336(s3)
    8000219a:	3ba010ef          	jal	80003554 <iput>
  end_op();
    8000219e:	489010ef          	jal	80003e26 <end_op>
  p->cwd = 0;
    800021a2:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    800021a6:	00010497          	auipc	s1,0x10
    800021aa:	21a48493          	addi	s1,s1,538 # 800123c0 <wait_lock>
    800021ae:	8526                	mv	a0,s1
    800021b0:	a1ffe0ef          	jal	80000bce <acquire>
  reparent(p);
    800021b4:	854e                	mv	a0,s3
    800021b6:	f3bff0ef          	jal	800020f0 <reparent>
  wakeup(p->parent);
    800021ba:	0389b503          	ld	a0,56(s3)
    800021be:	ec9ff0ef          	jal	80002086 <wakeup>
  acquire(&p->lock);
    800021c2:	854e                	mv	a0,s3
    800021c4:	a0bfe0ef          	jal	80000bce <acquire>
  p->xstate = status;
    800021c8:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    800021cc:	4795                	li	a5,5
    800021ce:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    800021d2:	8526                	mv	a0,s1
    800021d4:	a93fe0ef          	jal	80000c66 <release>
  sched();
    800021d8:	d7dff0ef          	jal	80001f54 <sched>
  panic("zombie exit");
    800021dc:	00005517          	auipc	a0,0x5
    800021e0:	01450513          	addi	a0,a0,20 # 800071f0 <etext+0x1f0>
    800021e4:	dfcfe0ef          	jal	800007e0 <panic>

00000000800021e8 <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    800021e8:	7179                	addi	sp,sp,-48
    800021ea:	f406                	sd	ra,40(sp)
    800021ec:	f022                	sd	s0,32(sp)
    800021ee:	ec26                	sd	s1,24(sp)
    800021f0:	e84a                	sd	s2,16(sp)
    800021f2:	e44e                	sd	s3,8(sp)
    800021f4:	1800                	addi	s0,sp,48
    800021f6:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    800021f8:	00010497          	auipc	s1,0x10
    800021fc:	5e048493          	addi	s1,s1,1504 # 800127d8 <proc>
    80002200:	00017997          	auipc	s3,0x17
    80002204:	9d898993          	addi	s3,s3,-1576 # 80018bd8 <tickslock>
    acquire(&p->lock);
    80002208:	8526                	mv	a0,s1
    8000220a:	9c5fe0ef          	jal	80000bce <acquire>
    if(p->pid == pid){
    8000220e:	589c                	lw	a5,48(s1)
    80002210:	01278b63          	beq	a5,s2,80002226 <kkill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002214:	8526                	mv	a0,s1
    80002216:	a51fe0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    8000221a:	19048493          	addi	s1,s1,400
    8000221e:	ff3495e3          	bne	s1,s3,80002208 <kkill+0x20>
  }
  return -1;
    80002222:	557d                	li	a0,-1
    80002224:	a819                	j	8000223a <kkill+0x52>
      p->killed = 1;
    80002226:	4785                	li	a5,1
    80002228:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    8000222a:	4c98                	lw	a4,24(s1)
    8000222c:	4789                	li	a5,2
    8000222e:	00f70d63          	beq	a4,a5,80002248 <kkill+0x60>
      release(&p->lock);
    80002232:	8526                	mv	a0,s1
    80002234:	a33fe0ef          	jal	80000c66 <release>
      return 0;
    80002238:	4501                	li	a0,0
}
    8000223a:	70a2                	ld	ra,40(sp)
    8000223c:	7402                	ld	s0,32(sp)
    8000223e:	64e2                	ld	s1,24(sp)
    80002240:	6942                	ld	s2,16(sp)
    80002242:	69a2                	ld	s3,8(sp)
    80002244:	6145                	addi	sp,sp,48
    80002246:	8082                	ret
        p->state = RUNNABLE;
    80002248:	478d                	li	a5,3
    8000224a:	cc9c                	sw	a5,24(s1)
    8000224c:	b7dd                	j	80002232 <kkill+0x4a>

000000008000224e <setkilled>:

void
setkilled(struct proc *p)
{
    8000224e:	1101                	addi	sp,sp,-32
    80002250:	ec06                	sd	ra,24(sp)
    80002252:	e822                	sd	s0,16(sp)
    80002254:	e426                	sd	s1,8(sp)
    80002256:	1000                	addi	s0,sp,32
    80002258:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000225a:	975fe0ef          	jal	80000bce <acquire>
  p->killed = 1;
    8000225e:	4785                	li	a5,1
    80002260:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    80002262:	8526                	mv	a0,s1
    80002264:	a03fe0ef          	jal	80000c66 <release>
}
    80002268:	60e2                	ld	ra,24(sp)
    8000226a:	6442                	ld	s0,16(sp)
    8000226c:	64a2                	ld	s1,8(sp)
    8000226e:	6105                	addi	sp,sp,32
    80002270:	8082                	ret

0000000080002272 <killed>:

int
killed(struct proc *p)
{
    80002272:	1101                	addi	sp,sp,-32
    80002274:	ec06                	sd	ra,24(sp)
    80002276:	e822                	sd	s0,16(sp)
    80002278:	e426                	sd	s1,8(sp)
    8000227a:	e04a                	sd	s2,0(sp)
    8000227c:	1000                	addi	s0,sp,32
    8000227e:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    80002280:	94ffe0ef          	jal	80000bce <acquire>
  k = p->killed;
    80002284:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    80002288:	8526                	mv	a0,s1
    8000228a:	9ddfe0ef          	jal	80000c66 <release>
  return k;
}
    8000228e:	854a                	mv	a0,s2
    80002290:	60e2                	ld	ra,24(sp)
    80002292:	6442                	ld	s0,16(sp)
    80002294:	64a2                	ld	s1,8(sp)
    80002296:	6902                	ld	s2,0(sp)
    80002298:	6105                	addi	sp,sp,32
    8000229a:	8082                	ret

000000008000229c <kwait>:
{
    8000229c:	715d                	addi	sp,sp,-80
    8000229e:	e486                	sd	ra,72(sp)
    800022a0:	e0a2                	sd	s0,64(sp)
    800022a2:	fc26                	sd	s1,56(sp)
    800022a4:	f84a                	sd	s2,48(sp)
    800022a6:	f44e                	sd	s3,40(sp)
    800022a8:	f052                	sd	s4,32(sp)
    800022aa:	ec56                	sd	s5,24(sp)
    800022ac:	e85a                	sd	s6,16(sp)
    800022ae:	e45e                	sd	s7,8(sp)
    800022b0:	e062                	sd	s8,0(sp)
    800022b2:	0880                	addi	s0,sp,80
    800022b4:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    800022b6:	e18ff0ef          	jal	800018ce <myproc>
    800022ba:	892a                	mv	s2,a0
  acquire(&wait_lock);
    800022bc:	00010517          	auipc	a0,0x10
    800022c0:	10450513          	addi	a0,a0,260 # 800123c0 <wait_lock>
    800022c4:	90bfe0ef          	jal	80000bce <acquire>
    havekids = 0;
    800022c8:	4b81                	li	s7,0
        if(pp->state == ZOMBIE){
    800022ca:	4a15                	li	s4,5
        havekids = 1;
    800022cc:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800022ce:	00017997          	auipc	s3,0x17
    800022d2:	90a98993          	addi	s3,s3,-1782 # 80018bd8 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    800022d6:	00010c17          	auipc	s8,0x10
    800022da:	0eac0c13          	addi	s8,s8,234 # 800123c0 <wait_lock>
    800022de:	a871                	j	8000237a <kwait+0xde>
          pid = pp->pid;
    800022e0:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    800022e4:	000b0c63          	beqz	s6,800022fc <kwait+0x60>
    800022e8:	4691                	li	a3,4
    800022ea:	02c48613          	addi	a2,s1,44
    800022ee:	85da                	mv	a1,s6
    800022f0:	05093503          	ld	a0,80(s2)
    800022f4:	aeeff0ef          	jal	800015e2 <copyout>
    800022f8:	02054b63          	bltz	a0,8000232e <kwait+0x92>
          freeproc(pp);
    800022fc:	8526                	mv	a0,s1
    800022fe:	859ff0ef          	jal	80001b56 <freeproc>
          release(&pp->lock);
    80002302:	8526                	mv	a0,s1
    80002304:	963fe0ef          	jal	80000c66 <release>
          release(&wait_lock);
    80002308:	00010517          	auipc	a0,0x10
    8000230c:	0b850513          	addi	a0,a0,184 # 800123c0 <wait_lock>
    80002310:	957fe0ef          	jal	80000c66 <release>
}
    80002314:	854e                	mv	a0,s3
    80002316:	60a6                	ld	ra,72(sp)
    80002318:	6406                	ld	s0,64(sp)
    8000231a:	74e2                	ld	s1,56(sp)
    8000231c:	7942                	ld	s2,48(sp)
    8000231e:	79a2                	ld	s3,40(sp)
    80002320:	7a02                	ld	s4,32(sp)
    80002322:	6ae2                	ld	s5,24(sp)
    80002324:	6b42                	ld	s6,16(sp)
    80002326:	6ba2                	ld	s7,8(sp)
    80002328:	6c02                	ld	s8,0(sp)
    8000232a:	6161                	addi	sp,sp,80
    8000232c:	8082                	ret
            release(&pp->lock);
    8000232e:	8526                	mv	a0,s1
    80002330:	937fe0ef          	jal	80000c66 <release>
            release(&wait_lock);
    80002334:	00010517          	auipc	a0,0x10
    80002338:	08c50513          	addi	a0,a0,140 # 800123c0 <wait_lock>
    8000233c:	92bfe0ef          	jal	80000c66 <release>
            return -1;
    80002340:	59fd                	li	s3,-1
    80002342:	bfc9                	j	80002314 <kwait+0x78>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002344:	19048493          	addi	s1,s1,400
    80002348:	03348063          	beq	s1,s3,80002368 <kwait+0xcc>
      if(pp->parent == p){
    8000234c:	7c9c                	ld	a5,56(s1)
    8000234e:	ff279be3          	bne	a5,s2,80002344 <kwait+0xa8>
        acquire(&pp->lock);
    80002352:	8526                	mv	a0,s1
    80002354:	87bfe0ef          	jal	80000bce <acquire>
        if(pp->state == ZOMBIE){
    80002358:	4c9c                	lw	a5,24(s1)
    8000235a:	f94783e3          	beq	a5,s4,800022e0 <kwait+0x44>
        release(&pp->lock);
    8000235e:	8526                	mv	a0,s1
    80002360:	907fe0ef          	jal	80000c66 <release>
        havekids = 1;
    80002364:	8756                	mv	a4,s5
    80002366:	bff9                	j	80002344 <kwait+0xa8>
    if(!havekids || killed(p)){
    80002368:	cf19                	beqz	a4,80002386 <kwait+0xea>
    8000236a:	854a                	mv	a0,s2
    8000236c:	f07ff0ef          	jal	80002272 <killed>
    80002370:	e919                	bnez	a0,80002386 <kwait+0xea>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80002372:	85e2                	mv	a1,s8
    80002374:	854a                	mv	a0,s2
    80002376:	cc5ff0ef          	jal	8000203a <sleep>
    havekids = 0;
    8000237a:	875e                	mv	a4,s7
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000237c:	00010497          	auipc	s1,0x10
    80002380:	45c48493          	addi	s1,s1,1116 # 800127d8 <proc>
    80002384:	b7e1                	j	8000234c <kwait+0xb0>
      release(&wait_lock);
    80002386:	00010517          	auipc	a0,0x10
    8000238a:	03a50513          	addi	a0,a0,58 # 800123c0 <wait_lock>
    8000238e:	8d9fe0ef          	jal	80000c66 <release>
      return -1;
    80002392:	59fd                	li	s3,-1
    80002394:	b741                	j	80002314 <kwait+0x78>

0000000080002396 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002396:	7179                	addi	sp,sp,-48
    80002398:	f406                	sd	ra,40(sp)
    8000239a:	f022                	sd	s0,32(sp)
    8000239c:	ec26                	sd	s1,24(sp)
    8000239e:	e84a                	sd	s2,16(sp)
    800023a0:	e44e                	sd	s3,8(sp)
    800023a2:	e052                	sd	s4,0(sp)
    800023a4:	1800                	addi	s0,sp,48
    800023a6:	84aa                	mv	s1,a0
    800023a8:	892e                	mv	s2,a1
    800023aa:	89b2                	mv	s3,a2
    800023ac:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800023ae:	d20ff0ef          	jal	800018ce <myproc>
  if(user_dst){
    800023b2:	cc99                	beqz	s1,800023d0 <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    800023b4:	86d2                	mv	a3,s4
    800023b6:	864e                	mv	a2,s3
    800023b8:	85ca                	mv	a1,s2
    800023ba:	6928                	ld	a0,80(a0)
    800023bc:	a26ff0ef          	jal	800015e2 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800023c0:	70a2                	ld	ra,40(sp)
    800023c2:	7402                	ld	s0,32(sp)
    800023c4:	64e2                	ld	s1,24(sp)
    800023c6:	6942                	ld	s2,16(sp)
    800023c8:	69a2                	ld	s3,8(sp)
    800023ca:	6a02                	ld	s4,0(sp)
    800023cc:	6145                	addi	sp,sp,48
    800023ce:	8082                	ret
    memmove((char *)dst, src, len);
    800023d0:	000a061b          	sext.w	a2,s4
    800023d4:	85ce                	mv	a1,s3
    800023d6:	854a                	mv	a0,s2
    800023d8:	927fe0ef          	jal	80000cfe <memmove>
    return 0;
    800023dc:	8526                	mv	a0,s1
    800023de:	b7cd                	j	800023c0 <either_copyout+0x2a>

00000000800023e0 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800023e0:	7179                	addi	sp,sp,-48
    800023e2:	f406                	sd	ra,40(sp)
    800023e4:	f022                	sd	s0,32(sp)
    800023e6:	ec26                	sd	s1,24(sp)
    800023e8:	e84a                	sd	s2,16(sp)
    800023ea:	e44e                	sd	s3,8(sp)
    800023ec:	e052                	sd	s4,0(sp)
    800023ee:	1800                	addi	s0,sp,48
    800023f0:	892a                	mv	s2,a0
    800023f2:	84ae                	mv	s1,a1
    800023f4:	89b2                	mv	s3,a2
    800023f6:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800023f8:	cd6ff0ef          	jal	800018ce <myproc>
  if(user_src){
    800023fc:	cc99                	beqz	s1,8000241a <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    800023fe:	86d2                	mv	a3,s4
    80002400:	864e                	mv	a2,s3
    80002402:	85ca                	mv	a1,s2
    80002404:	6928                	ld	a0,80(a0)
    80002406:	ac0ff0ef          	jal	800016c6 <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    8000240a:	70a2                	ld	ra,40(sp)
    8000240c:	7402                	ld	s0,32(sp)
    8000240e:	64e2                	ld	s1,24(sp)
    80002410:	6942                	ld	s2,16(sp)
    80002412:	69a2                	ld	s3,8(sp)
    80002414:	6a02                	ld	s4,0(sp)
    80002416:	6145                	addi	sp,sp,48
    80002418:	8082                	ret
    memmove(dst, (char*)src, len);
    8000241a:	000a061b          	sext.w	a2,s4
    8000241e:	85ce                	mv	a1,s3
    80002420:	854a                	mv	a0,s2
    80002422:	8ddfe0ef          	jal	80000cfe <memmove>
    return 0;
    80002426:	8526                	mv	a0,s1
    80002428:	b7cd                	j	8000240a <either_copyin+0x2a>

000000008000242a <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    8000242a:	715d                	addi	sp,sp,-80
    8000242c:	e486                	sd	ra,72(sp)
    8000242e:	e0a2                	sd	s0,64(sp)
    80002430:	fc26                	sd	s1,56(sp)
    80002432:	f84a                	sd	s2,48(sp)
    80002434:	f44e                	sd	s3,40(sp)
    80002436:	f052                	sd	s4,32(sp)
    80002438:	ec56                	sd	s5,24(sp)
    8000243a:	e85a                	sd	s6,16(sp)
    8000243c:	e45e                	sd	s7,8(sp)
    8000243e:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80002440:	00005517          	auipc	a0,0x5
    80002444:	c3850513          	addi	a0,a0,-968 # 80007078 <etext+0x78>
    80002448:	8b2fe0ef          	jal	800004fa <printf>
#ifdef FCFS
  printf("PID\tState\tCTime\tName\t(FCFS Scheduler)\n");
#else
  printf("PID\tState\tCTime\tName\t(Round-Robin Scheduler)\n");
    8000244c:	00005517          	auipc	a0,0x5
    80002450:	dbc50513          	addi	a0,a0,-580 # 80007208 <etext+0x208>
    80002454:	8a6fe0ef          	jal	800004fa <printf>
#endif
  
  for(p = proc; p < &proc[NPROC]; p++){
    80002458:	00010497          	auipc	s1,0x10
    8000245c:	4d848493          	addi	s1,s1,1240 # 80012930 <proc+0x158>
    80002460:	00017917          	auipc	s2,0x17
    80002464:	8d090913          	addi	s2,s2,-1840 # 80018d30 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002468:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    8000246a:	00005997          	auipc	s3,0x5
    8000246e:	d9698993          	addi	s3,s3,-618 # 80007200 <etext+0x200>
    printf("%d\t%s\t%ld\t%s", p->pid, state, p->ctime, p->name);
    80002472:	00005a97          	auipc	s5,0x5
    80002476:	dc6a8a93          	addi	s5,s5,-570 # 80007238 <etext+0x238>
    printf("\n");
    8000247a:	00005a17          	auipc	s4,0x5
    8000247e:	bfea0a13          	addi	s4,s4,-1026 # 80007078 <etext+0x78>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002482:	00005b97          	auipc	s7,0x5
    80002486:	2e6b8b93          	addi	s7,s7,742 # 80007768 <states.0>
    8000248a:	a831                	j	800024a6 <procdump+0x7c>
    printf("%d\t%s\t%ld\t%s", p->pid, state, p->ctime, p->name);
    8000248c:	6b14                	ld	a3,16(a4)
    8000248e:	ed872583          	lw	a1,-296(a4)
    80002492:	8556                	mv	a0,s5
    80002494:	866fe0ef          	jal	800004fa <printf>
    printf("\n");
    80002498:	8552                	mv	a0,s4
    8000249a:	860fe0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    8000249e:	19048493          	addi	s1,s1,400
    800024a2:	03248263          	beq	s1,s2,800024c6 <procdump+0x9c>
    if(p->state == UNUSED)
    800024a6:	8726                	mv	a4,s1
    800024a8:	ec04a783          	lw	a5,-320(s1)
    800024ac:	dbed                	beqz	a5,8000249e <procdump+0x74>
      state = "???";
    800024ae:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800024b0:	fcfb6ee3          	bltu	s6,a5,8000248c <procdump+0x62>
    800024b4:	02079693          	slli	a3,a5,0x20
    800024b8:	01d6d793          	srli	a5,a3,0x1d
    800024bc:	97de                	add	a5,a5,s7
    800024be:	6390                	ld	a2,0(a5)
    800024c0:	f671                	bnez	a2,8000248c <procdump+0x62>
      state = "???";
    800024c2:	864e                	mv	a2,s3
    800024c4:	b7e1                	j	8000248c <procdump+0x62>
  }
}
    800024c6:	60a6                	ld	ra,72(sp)
    800024c8:	6406                	ld	s0,64(sp)
    800024ca:	74e2                	ld	s1,56(sp)
    800024cc:	7942                	ld	s2,48(sp)
    800024ce:	79a2                	ld	s3,40(sp)
    800024d0:	7a02                	ld	s4,32(sp)
    800024d2:	6ae2                	ld	s5,24(sp)
    800024d4:	6b42                	ld	s6,16(sp)
    800024d6:	6ba2                	ld	s7,8(sp)
    800024d8:	6161                	addi	sp,sp,80
    800024da:	8082                	ret

00000000800024dc <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    800024dc:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    800024e0:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    800024e4:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    800024e6:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    800024e8:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    800024ec:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    800024f0:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    800024f4:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    800024f8:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800024fc:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    80002500:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    80002504:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    80002508:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    8000250c:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    80002510:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    80002514:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    80002518:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    8000251a:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    8000251c:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    80002520:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    80002524:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    80002528:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    8000252c:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    80002530:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    80002534:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    80002538:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    8000253c:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    80002540:	0685bd83          	ld	s11,104(a1)
        
        ret
    80002544:	8082                	ret

0000000080002546 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80002546:	1141                	addi	sp,sp,-16
    80002548:	e406                	sd	ra,8(sp)
    8000254a:	e022                	sd	s0,0(sp)
    8000254c:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    8000254e:	00005597          	auipc	a1,0x5
    80002552:	d2a58593          	addi	a1,a1,-726 # 80007278 <etext+0x278>
    80002556:	00016517          	auipc	a0,0x16
    8000255a:	68250513          	addi	a0,a0,1666 # 80018bd8 <tickslock>
    8000255e:	df0fe0ef          	jal	80000b4e <initlock>
}
    80002562:	60a2                	ld	ra,8(sp)
    80002564:	6402                	ld	s0,0(sp)
    80002566:	0141                	addi	sp,sp,16
    80002568:	8082                	ret

000000008000256a <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    8000256a:	1141                	addi	sp,sp,-16
    8000256c:	e422                	sd	s0,8(sp)
    8000256e:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002570:	00003797          	auipc	a5,0x3
    80002574:	00078793          	mv	a5,a5
    80002578:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    8000257c:	6422                	ld	s0,8(sp)
    8000257e:	0141                	addi	sp,sp,16
    80002580:	8082                	ret

0000000080002582 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80002582:	1141                	addi	sp,sp,-16
    80002584:	e406                	sd	ra,8(sp)
    80002586:	e022                	sd	s0,0(sp)
    80002588:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000258a:	b44ff0ef          	jal	800018ce <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000258e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80002592:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002594:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002598:	04000737          	lui	a4,0x4000
    8000259c:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    8000259e:	0732                	slli	a4,a4,0xc
    800025a0:	00004797          	auipc	a5,0x4
    800025a4:	a6078793          	addi	a5,a5,-1440 # 80006000 <_trampoline>
    800025a8:	00004697          	auipc	a3,0x4
    800025ac:	a5868693          	addi	a3,a3,-1448 # 80006000 <_trampoline>
    800025b0:	8f95                	sub	a5,a5,a3
    800025b2:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r" (x));
    800025b4:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    800025b8:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    800025ba:	18002773          	csrr	a4,satp
    800025be:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800025c0:	6d38                	ld	a4,88(a0)
    800025c2:	613c                	ld	a5,64(a0)
    800025c4:	6685                	lui	a3,0x1
    800025c6:	97b6                	add	a5,a5,a3
    800025c8:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800025ca:	6d3c                	ld	a5,88(a0)
    800025cc:	00000717          	auipc	a4,0x0
    800025d0:	0f870713          	addi	a4,a4,248 # 800026c4 <usertrap>
    800025d4:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    800025d6:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    800025d8:	8712                	mv	a4,tp
    800025da:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800025dc:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    800025e0:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    800025e4:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800025e8:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    800025ec:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    800025ee:	6f9c                	ld	a5,24(a5)
    800025f0:	14179073          	csrw	sepc,a5
}
    800025f4:	60a2                	ld	ra,8(sp)
    800025f6:	6402                	ld	s0,0(sp)
    800025f8:	0141                	addi	sp,sp,16
    800025fa:	8082                	ret

00000000800025fc <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800025fc:	1101                	addi	sp,sp,-32
    800025fe:	ec06                	sd	ra,24(sp)
    80002600:	e822                	sd	s0,16(sp)
    80002602:	1000                	addi	s0,sp,32
  if(cpuid() == 0){
    80002604:	a9eff0ef          	jal	800018a2 <cpuid>
    80002608:	cd11                	beqz	a0,80002624 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    8000260a:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    8000260e:	000f4737          	lui	a4,0xf4
    80002612:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80002616:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80002618:	14d79073          	csrw	stimecmp,a5
}
    8000261c:	60e2                	ld	ra,24(sp)
    8000261e:	6442                	ld	s0,16(sp)
    80002620:	6105                	addi	sp,sp,32
    80002622:	8082                	ret
    80002624:	e426                	sd	s1,8(sp)
    acquire(&tickslock);
    80002626:	00016497          	auipc	s1,0x16
    8000262a:	5b248493          	addi	s1,s1,1458 # 80018bd8 <tickslock>
    8000262e:	8526                	mv	a0,s1
    80002630:	d9efe0ef          	jal	80000bce <acquire>
    ticks++;
    80002634:	00008517          	auipc	a0,0x8
    80002638:	c7450513          	addi	a0,a0,-908 # 8000a2a8 <ticks>
    8000263c:	411c                	lw	a5,0(a0)
    8000263e:	2785                	addiw	a5,a5,1
    80002640:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    80002642:	a45ff0ef          	jal	80002086 <wakeup>
    release(&tickslock);
    80002646:	8526                	mv	a0,s1
    80002648:	e1efe0ef          	jal	80000c66 <release>
    8000264c:	64a2                	ld	s1,8(sp)
    8000264e:	bf75                	j	8000260a <clockintr+0xe>

0000000080002650 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80002650:	1101                	addi	sp,sp,-32
    80002652:	ec06                	sd	ra,24(sp)
    80002654:	e822                	sd	s0,16(sp)
    80002656:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002658:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    8000265c:	57fd                	li	a5,-1
    8000265e:	17fe                	slli	a5,a5,0x3f
    80002660:	07a5                	addi	a5,a5,9
    80002662:	00f70c63          	beq	a4,a5,8000267a <devintr+0x2a>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    80002666:	57fd                	li	a5,-1
    80002668:	17fe                	slli	a5,a5,0x3f
    8000266a:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    8000266c:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    8000266e:	04f70763          	beq	a4,a5,800026bc <devintr+0x6c>
  }
}
    80002672:	60e2                	ld	ra,24(sp)
    80002674:	6442                	ld	s0,16(sp)
    80002676:	6105                	addi	sp,sp,32
    80002678:	8082                	ret
    8000267a:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    8000267c:	7a1020ef          	jal	8000561c <plic_claim>
    80002680:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    80002682:	47a9                	li	a5,10
    80002684:	00f50963          	beq	a0,a5,80002696 <devintr+0x46>
    } else if(irq == VIRTIO0_IRQ){
    80002688:	4785                	li	a5,1
    8000268a:	00f50963          	beq	a0,a5,8000269c <devintr+0x4c>
    return 1;
    8000268e:	4505                	li	a0,1
    } else if(irq){
    80002690:	e889                	bnez	s1,800026a2 <devintr+0x52>
    80002692:	64a2                	ld	s1,8(sp)
    80002694:	bff9                	j	80002672 <devintr+0x22>
      uartintr();
    80002696:	b1afe0ef          	jal	800009b0 <uartintr>
    if(irq)
    8000269a:	a819                	j	800026b0 <devintr+0x60>
      virtio_disk_intr();
    8000269c:	446030ef          	jal	80005ae2 <virtio_disk_intr>
    if(irq)
    800026a0:	a801                	j	800026b0 <devintr+0x60>
      printf("unexpected interrupt irq=%d\n", irq);
    800026a2:	85a6                	mv	a1,s1
    800026a4:	00005517          	auipc	a0,0x5
    800026a8:	bdc50513          	addi	a0,a0,-1060 # 80007280 <etext+0x280>
    800026ac:	e4ffd0ef          	jal	800004fa <printf>
      plic_complete(irq);
    800026b0:	8526                	mv	a0,s1
    800026b2:	78b020ef          	jal	8000563c <plic_complete>
    return 1;
    800026b6:	4505                	li	a0,1
    800026b8:	64a2                	ld	s1,8(sp)
    800026ba:	bf65                	j	80002672 <devintr+0x22>
    clockintr();
    800026bc:	f41ff0ef          	jal	800025fc <clockintr>
    return 2;
    800026c0:	4509                	li	a0,2
    800026c2:	bf45                	j	80002672 <devintr+0x22>

00000000800026c4 <usertrap>:
{
    800026c4:	1101                	addi	sp,sp,-32
    800026c6:	ec06                	sd	ra,24(sp)
    800026c8:	e822                	sd	s0,16(sp)
    800026ca:	e426                	sd	s1,8(sp)
    800026cc:	e04a                	sd	s2,0(sp)
    800026ce:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800026d0:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    800026d4:	1007f793          	andi	a5,a5,256
    800026d8:	eba5                	bnez	a5,80002748 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r" (x));
    800026da:	00003797          	auipc	a5,0x3
    800026de:	e9678793          	addi	a5,a5,-362 # 80005570 <kernelvec>
    800026e2:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800026e6:	9e8ff0ef          	jal	800018ce <myproc>
    800026ea:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    800026ec:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800026ee:	14102773          	csrr	a4,sepc
    800026f2:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    800026f4:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    800026f8:	47a1                	li	a5,8
    800026fa:	04f70d63          	beq	a4,a5,80002754 <usertrap+0x90>
  } else if((which_dev = devintr()) != 0){
    800026fe:	f53ff0ef          	jal	80002650 <devintr>
    80002702:	892a                	mv	s2,a0
    80002704:	e945                	bnez	a0,800027b4 <usertrap+0xf0>
    80002706:	14202773          	csrr	a4,scause
  } else if((r_scause() == 15 || r_scause() == 13) &&
    8000270a:	47bd                	li	a5,15
    8000270c:	08f70863          	beq	a4,a5,8000279c <usertrap+0xd8>
    80002710:	14202773          	csrr	a4,scause
    80002714:	47b5                	li	a5,13
    80002716:	08f70363          	beq	a4,a5,8000279c <usertrap+0xd8>
    8000271a:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    8000271e:	5890                	lw	a2,48(s1)
    80002720:	00005517          	auipc	a0,0x5
    80002724:	ba050513          	addi	a0,a0,-1120 # 800072c0 <etext+0x2c0>
    80002728:	dd3fd0ef          	jal	800004fa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000272c:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002730:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80002734:	00005517          	auipc	a0,0x5
    80002738:	bbc50513          	addi	a0,a0,-1092 # 800072f0 <etext+0x2f0>
    8000273c:	dbffd0ef          	jal	800004fa <printf>
    setkilled(p);
    80002740:	8526                	mv	a0,s1
    80002742:	b0dff0ef          	jal	8000224e <setkilled>
    80002746:	a035                	j	80002772 <usertrap+0xae>
    panic("usertrap: not from user mode");
    80002748:	00005517          	auipc	a0,0x5
    8000274c:	b5850513          	addi	a0,a0,-1192 # 800072a0 <etext+0x2a0>
    80002750:	890fe0ef          	jal	800007e0 <panic>
    if(killed(p))
    80002754:	b1fff0ef          	jal	80002272 <killed>
    80002758:	ed15                	bnez	a0,80002794 <usertrap+0xd0>
    p->trapframe->epc += 4;
    8000275a:	6cb8                	ld	a4,88(s1)
    8000275c:	6f1c                	ld	a5,24(a4)
    8000275e:	0791                	addi	a5,a5,4
    80002760:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002762:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002766:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000276a:	10079073          	csrw	sstatus,a5
    syscall();
    8000276e:	246000ef          	jal	800029b4 <syscall>
  if(killed(p))
    80002772:	8526                	mv	a0,s1
    80002774:	affff0ef          	jal	80002272 <killed>
    80002778:	e139                	bnez	a0,800027be <usertrap+0xfa>
  prepare_return();
    8000277a:	e09ff0ef          	jal	80002582 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    8000277e:	68a8                	ld	a0,80(s1)
    80002780:	8131                	srli	a0,a0,0xc
    80002782:	57fd                	li	a5,-1
    80002784:	17fe                	slli	a5,a5,0x3f
    80002786:	8d5d                	or	a0,a0,a5
}
    80002788:	60e2                	ld	ra,24(sp)
    8000278a:	6442                	ld	s0,16(sp)
    8000278c:	64a2                	ld	s1,8(sp)
    8000278e:	6902                	ld	s2,0(sp)
    80002790:	6105                	addi	sp,sp,32
    80002792:	8082                	ret
      kexit(-1);
    80002794:	557d                	li	a0,-1
    80002796:	9b1ff0ef          	jal	80002146 <kexit>
    8000279a:	b7c1                	j	8000275a <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r" (x) );
    8000279c:	143025f3          	csrr	a1,stval
  asm volatile("csrr %0, scause" : "=r" (x) );
    800027a0:	14202673          	csrr	a2,scause
            vmfault(p->pagetable, r_stval(), (r_scause() == 13)? 1 : 0) != 0) {
    800027a4:	164d                	addi	a2,a2,-13 # ff3 <_entry-0x7ffff00d>
    800027a6:	00163613          	seqz	a2,a2
    800027aa:	68a8                	ld	a0,80(s1)
    800027ac:	db5fe0ef          	jal	80001560 <vmfault>
  } else if((r_scause() == 15 || r_scause() == 13) &&
    800027b0:	f169                	bnez	a0,80002772 <usertrap+0xae>
    800027b2:	b7a5                	j	8000271a <usertrap+0x56>
  if(killed(p))
    800027b4:	8526                	mv	a0,s1
    800027b6:	abdff0ef          	jal	80002272 <killed>
    800027ba:	c511                	beqz	a0,800027c6 <usertrap+0x102>
    800027bc:	a011                	j	800027c0 <usertrap+0xfc>
    800027be:	4901                	li	s2,0
    kexit(-1);
    800027c0:	557d                	li	a0,-1
    800027c2:	985ff0ef          	jal	80002146 <kexit>
  if(which_dev == 2)
    800027c6:	4789                	li	a5,2
    800027c8:	faf919e3          	bne	s2,a5,8000277a <usertrap+0xb6>
    yield();
    800027cc:	843ff0ef          	jal	8000200e <yield>
    800027d0:	b76d                	j	8000277a <usertrap+0xb6>

00000000800027d2 <kerneltrap>:
{
    800027d2:	7179                	addi	sp,sp,-48
    800027d4:	f406                	sd	ra,40(sp)
    800027d6:	f022                	sd	s0,32(sp)
    800027d8:	ec26                	sd	s1,24(sp)
    800027da:	e84a                	sd	s2,16(sp)
    800027dc:	e44e                	sd	s3,8(sp)
    800027de:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800027e0:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800027e4:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    800027e8:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    800027ec:	1004f793          	andi	a5,s1,256
    800027f0:	c795                	beqz	a5,8000281c <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800027f2:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800027f6:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    800027f8:	eb85                	bnez	a5,80002828 <kerneltrap+0x56>
  if((which_dev = devintr()) == 0){
    800027fa:	e57ff0ef          	jal	80002650 <devintr>
    800027fe:	c91d                	beqz	a0,80002834 <kerneltrap+0x62>
  if(which_dev == 2 && myproc() != 0)
    80002800:	4789                	li	a5,2
    80002802:	04f50a63          	beq	a0,a5,80002856 <kerneltrap+0x84>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002806:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000280a:	10049073          	csrw	sstatus,s1
}
    8000280e:	70a2                	ld	ra,40(sp)
    80002810:	7402                	ld	s0,32(sp)
    80002812:	64e2                	ld	s1,24(sp)
    80002814:	6942                	ld	s2,16(sp)
    80002816:	69a2                	ld	s3,8(sp)
    80002818:	6145                	addi	sp,sp,48
    8000281a:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    8000281c:	00005517          	auipc	a0,0x5
    80002820:	afc50513          	addi	a0,a0,-1284 # 80007318 <etext+0x318>
    80002824:	fbdfd0ef          	jal	800007e0 <panic>
    panic("kerneltrap: interrupts enabled");
    80002828:	00005517          	auipc	a0,0x5
    8000282c:	b1850513          	addi	a0,a0,-1256 # 80007340 <etext+0x340>
    80002830:	fb1fd0ef          	jal	800007e0 <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002834:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002838:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    8000283c:	85ce                	mv	a1,s3
    8000283e:	00005517          	auipc	a0,0x5
    80002842:	b2250513          	addi	a0,a0,-1246 # 80007360 <etext+0x360>
    80002846:	cb5fd0ef          	jal	800004fa <printf>
    panic("kerneltrap");
    8000284a:	00005517          	auipc	a0,0x5
    8000284e:	b3e50513          	addi	a0,a0,-1218 # 80007388 <etext+0x388>
    80002852:	f8ffd0ef          	jal	800007e0 <panic>
  if(which_dev == 2 && myproc() != 0)
    80002856:	878ff0ef          	jal	800018ce <myproc>
    8000285a:	d555                	beqz	a0,80002806 <kerneltrap+0x34>
    yield();
    8000285c:	fb2ff0ef          	jal	8000200e <yield>
    80002860:	b75d                	j	80002806 <kerneltrap+0x34>

0000000080002862 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002862:	1101                	addi	sp,sp,-32
    80002864:	ec06                	sd	ra,24(sp)
    80002866:	e822                	sd	s0,16(sp)
    80002868:	e426                	sd	s1,8(sp)
    8000286a:	1000                	addi	s0,sp,32
    8000286c:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    8000286e:	860ff0ef          	jal	800018ce <myproc>
  switch (n) {
    80002872:	4795                	li	a5,5
    80002874:	0497e163          	bltu	a5,s1,800028b6 <argraw+0x54>
    80002878:	048a                	slli	s1,s1,0x2
    8000287a:	00005717          	auipc	a4,0x5
    8000287e:	f1e70713          	addi	a4,a4,-226 # 80007798 <states.0+0x30>
    80002882:	94ba                	add	s1,s1,a4
    80002884:	409c                	lw	a5,0(s1)
    80002886:	97ba                	add	a5,a5,a4
    80002888:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    8000288a:	6d3c                	ld	a5,88(a0)
    8000288c:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    8000288e:	60e2                	ld	ra,24(sp)
    80002890:	6442                	ld	s0,16(sp)
    80002892:	64a2                	ld	s1,8(sp)
    80002894:	6105                	addi	sp,sp,32
    80002896:	8082                	ret
    return p->trapframe->a1;
    80002898:	6d3c                	ld	a5,88(a0)
    8000289a:	7fa8                	ld	a0,120(a5)
    8000289c:	bfcd                	j	8000288e <argraw+0x2c>
    return p->trapframe->a2;
    8000289e:	6d3c                	ld	a5,88(a0)
    800028a0:	63c8                	ld	a0,128(a5)
    800028a2:	b7f5                	j	8000288e <argraw+0x2c>
    return p->trapframe->a3;
    800028a4:	6d3c                	ld	a5,88(a0)
    800028a6:	67c8                	ld	a0,136(a5)
    800028a8:	b7dd                	j	8000288e <argraw+0x2c>
    return p->trapframe->a4;
    800028aa:	6d3c                	ld	a5,88(a0)
    800028ac:	6bc8                	ld	a0,144(a5)
    800028ae:	b7c5                	j	8000288e <argraw+0x2c>
    return p->trapframe->a5;
    800028b0:	6d3c                	ld	a5,88(a0)
    800028b2:	6fc8                	ld	a0,152(a5)
    800028b4:	bfe9                	j	8000288e <argraw+0x2c>
  panic("argraw");
    800028b6:	00005517          	auipc	a0,0x5
    800028ba:	ae250513          	addi	a0,a0,-1310 # 80007398 <etext+0x398>
    800028be:	f23fd0ef          	jal	800007e0 <panic>

00000000800028c2 <fetchaddr>:
{
    800028c2:	1101                	addi	sp,sp,-32
    800028c4:	ec06                	sd	ra,24(sp)
    800028c6:	e822                	sd	s0,16(sp)
    800028c8:	e426                	sd	s1,8(sp)
    800028ca:	e04a                	sd	s2,0(sp)
    800028cc:	1000                	addi	s0,sp,32
    800028ce:	84aa                	mv	s1,a0
    800028d0:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800028d2:	ffdfe0ef          	jal	800018ce <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    800028d6:	653c                	ld	a5,72(a0)
    800028d8:	02f4f663          	bgeu	s1,a5,80002904 <fetchaddr+0x42>
    800028dc:	00848713          	addi	a4,s1,8
    800028e0:	02e7e463          	bltu	a5,a4,80002908 <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    800028e4:	46a1                	li	a3,8
    800028e6:	8626                	mv	a2,s1
    800028e8:	85ca                	mv	a1,s2
    800028ea:	6928                	ld	a0,80(a0)
    800028ec:	ddbfe0ef          	jal	800016c6 <copyin>
    800028f0:	00a03533          	snez	a0,a0
    800028f4:	40a00533          	neg	a0,a0
}
    800028f8:	60e2                	ld	ra,24(sp)
    800028fa:	6442                	ld	s0,16(sp)
    800028fc:	64a2                	ld	s1,8(sp)
    800028fe:	6902                	ld	s2,0(sp)
    80002900:	6105                	addi	sp,sp,32
    80002902:	8082                	ret
    return -1;
    80002904:	557d                	li	a0,-1
    80002906:	bfcd                	j	800028f8 <fetchaddr+0x36>
    80002908:	557d                	li	a0,-1
    8000290a:	b7fd                	j	800028f8 <fetchaddr+0x36>

000000008000290c <fetchstr>:
{
    8000290c:	7179                	addi	sp,sp,-48
    8000290e:	f406                	sd	ra,40(sp)
    80002910:	f022                	sd	s0,32(sp)
    80002912:	ec26                	sd	s1,24(sp)
    80002914:	e84a                	sd	s2,16(sp)
    80002916:	e44e                	sd	s3,8(sp)
    80002918:	1800                	addi	s0,sp,48
    8000291a:	892a                	mv	s2,a0
    8000291c:	84ae                	mv	s1,a1
    8000291e:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80002920:	faffe0ef          	jal	800018ce <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    80002924:	86ce                	mv	a3,s3
    80002926:	864a                	mv	a2,s2
    80002928:	85a6                	mv	a1,s1
    8000292a:	6928                	ld	a0,80(a0)
    8000292c:	b5dfe0ef          	jal	80001488 <copyinstr>
    80002930:	00054c63          	bltz	a0,80002948 <fetchstr+0x3c>
  return strlen(buf);
    80002934:	8526                	mv	a0,s1
    80002936:	cdcfe0ef          	jal	80000e12 <strlen>
}
    8000293a:	70a2                	ld	ra,40(sp)
    8000293c:	7402                	ld	s0,32(sp)
    8000293e:	64e2                	ld	s1,24(sp)
    80002940:	6942                	ld	s2,16(sp)
    80002942:	69a2                	ld	s3,8(sp)
    80002944:	6145                	addi	sp,sp,48
    80002946:	8082                	ret
    return -1;
    80002948:	557d                	li	a0,-1
    8000294a:	bfc5                	j	8000293a <fetchstr+0x2e>

000000008000294c <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    8000294c:	1101                	addi	sp,sp,-32
    8000294e:	ec06                	sd	ra,24(sp)
    80002950:	e822                	sd	s0,16(sp)
    80002952:	e426                	sd	s1,8(sp)
    80002954:	1000                	addi	s0,sp,32
    80002956:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002958:	f0bff0ef          	jal	80002862 <argraw>
    8000295c:	c088                	sw	a0,0(s1)
}
    8000295e:	60e2                	ld	ra,24(sp)
    80002960:	6442                	ld	s0,16(sp)
    80002962:	64a2                	ld	s1,8(sp)
    80002964:	6105                	addi	sp,sp,32
    80002966:	8082                	ret

0000000080002968 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002968:	1101                	addi	sp,sp,-32
    8000296a:	ec06                	sd	ra,24(sp)
    8000296c:	e822                	sd	s0,16(sp)
    8000296e:	e426                	sd	s1,8(sp)
    80002970:	1000                	addi	s0,sp,32
    80002972:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002974:	eefff0ef          	jal	80002862 <argraw>
    80002978:	e088                	sd	a0,0(s1)
}
    8000297a:	60e2                	ld	ra,24(sp)
    8000297c:	6442                	ld	s0,16(sp)
    8000297e:	64a2                	ld	s1,8(sp)
    80002980:	6105                	addi	sp,sp,32
    80002982:	8082                	ret

0000000080002984 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002984:	7179                	addi	sp,sp,-48
    80002986:	f406                	sd	ra,40(sp)
    80002988:	f022                	sd	s0,32(sp)
    8000298a:	ec26                	sd	s1,24(sp)
    8000298c:	e84a                	sd	s2,16(sp)
    8000298e:	1800                	addi	s0,sp,48
    80002990:	84ae                	mv	s1,a1
    80002992:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    80002994:	fd840593          	addi	a1,s0,-40
    80002998:	fd1ff0ef          	jal	80002968 <argaddr>
  return fetchstr(addr, buf, max);
    8000299c:	864a                	mv	a2,s2
    8000299e:	85a6                	mv	a1,s1
    800029a0:	fd843503          	ld	a0,-40(s0)
    800029a4:	f69ff0ef          	jal	8000290c <fetchstr>
}
    800029a8:	70a2                	ld	ra,40(sp)
    800029aa:	7402                	ld	s0,32(sp)
    800029ac:	64e2                	ld	s1,24(sp)
    800029ae:	6942                	ld	s2,16(sp)
    800029b0:	6145                	addi	sp,sp,48
    800029b2:	8082                	ret

00000000800029b4 <syscall>:
[SYS_setnice] sys_setnice,
};

void
syscall(void)
{
    800029b4:	1101                	addi	sp,sp,-32
    800029b6:	ec06                	sd	ra,24(sp)
    800029b8:	e822                	sd	s0,16(sp)
    800029ba:	e426                	sd	s1,8(sp)
    800029bc:	e04a                	sd	s2,0(sp)
    800029be:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    800029c0:	f0ffe0ef          	jal	800018ce <myproc>
    800029c4:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    800029c6:	05853903          	ld	s2,88(a0)
    800029ca:	0a893783          	ld	a5,168(s2)
    800029ce:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    800029d2:	37fd                	addiw	a5,a5,-1
    800029d4:	4759                	li	a4,22
    800029d6:	00f76f63          	bltu	a4,a5,800029f4 <syscall+0x40>
    800029da:	00369713          	slli	a4,a3,0x3
    800029de:	00005797          	auipc	a5,0x5
    800029e2:	dd278793          	addi	a5,a5,-558 # 800077b0 <syscalls>
    800029e6:	97ba                	add	a5,a5,a4
    800029e8:	639c                	ld	a5,0(a5)
    800029ea:	c789                	beqz	a5,800029f4 <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    800029ec:	9782                	jalr	a5
    800029ee:	06a93823          	sd	a0,112(s2)
    800029f2:	a829                	j	80002a0c <syscall+0x58>
  } else {
    printf("%d %s: unknown sys call %d\n",
    800029f4:	15848613          	addi	a2,s1,344
    800029f8:	588c                	lw	a1,48(s1)
    800029fa:	00005517          	auipc	a0,0x5
    800029fe:	9a650513          	addi	a0,a0,-1626 # 800073a0 <etext+0x3a0>
    80002a02:	af9fd0ef          	jal	800004fa <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002a06:	6cbc                	ld	a5,88(s1)
    80002a08:	577d                	li	a4,-1
    80002a0a:	fbb8                	sd	a4,112(a5)
  }
}
    80002a0c:	60e2                	ld	ra,24(sp)
    80002a0e:	6442                	ld	s0,16(sp)
    80002a10:	64a2                	ld	s1,8(sp)
    80002a12:	6902                	ld	s2,0(sp)
    80002a14:	6105                	addi	sp,sp,32
    80002a16:	8082                	ret

0000000080002a18 <sys_exit>:
  uint64 count;
} readcount;

uint64
sys_exit(void)
{
    80002a18:	1101                	addi	sp,sp,-32
    80002a1a:	ec06                	sd	ra,24(sp)
    80002a1c:	e822                	sd	s0,16(sp)
    80002a1e:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002a20:	fec40593          	addi	a1,s0,-20
    80002a24:	4501                	li	a0,0
    80002a26:	f27ff0ef          	jal	8000294c <argint>
  kexit(n);
    80002a2a:	fec42503          	lw	a0,-20(s0)
    80002a2e:	f18ff0ef          	jal	80002146 <kexit>
  return 0;  // not reached
}
    80002a32:	4501                	li	a0,0
    80002a34:	60e2                	ld	ra,24(sp)
    80002a36:	6442                	ld	s0,16(sp)
    80002a38:	6105                	addi	sp,sp,32
    80002a3a:	8082                	ret

0000000080002a3c <sys_getpid>:

uint64
sys_getpid(void)
{
    80002a3c:	1141                	addi	sp,sp,-16
    80002a3e:	e406                	sd	ra,8(sp)
    80002a40:	e022                	sd	s0,0(sp)
    80002a42:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002a44:	e8bfe0ef          	jal	800018ce <myproc>
}
    80002a48:	5908                	lw	a0,48(a0)
    80002a4a:	60a2                	ld	ra,8(sp)
    80002a4c:	6402                	ld	s0,0(sp)
    80002a4e:	0141                	addi	sp,sp,16
    80002a50:	8082                	ret

0000000080002a52 <sys_fork>:

uint64
sys_fork(void)
{
    80002a52:	1141                	addi	sp,sp,-16
    80002a54:	e406                	sd	ra,8(sp)
    80002a56:	e022                	sd	s0,0(sp)
    80002a58:	0800                	addi	s0,sp,16
  return kfork();
    80002a5a:	ab6ff0ef          	jal	80001d10 <kfork>
}
    80002a5e:	60a2                	ld	ra,8(sp)
    80002a60:	6402                	ld	s0,0(sp)
    80002a62:	0141                	addi	sp,sp,16
    80002a64:	8082                	ret

0000000080002a66 <sys_wait>:

uint64
sys_wait(void)
{
    80002a66:	1101                	addi	sp,sp,-32
    80002a68:	ec06                	sd	ra,24(sp)
    80002a6a:	e822                	sd	s0,16(sp)
    80002a6c:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002a6e:	fe840593          	addi	a1,s0,-24
    80002a72:	4501                	li	a0,0
    80002a74:	ef5ff0ef          	jal	80002968 <argaddr>
  return kwait(p);
    80002a78:	fe843503          	ld	a0,-24(s0)
    80002a7c:	821ff0ef          	jal	8000229c <kwait>
}
    80002a80:	60e2                	ld	ra,24(sp)
    80002a82:	6442                	ld	s0,16(sp)
    80002a84:	6105                	addi	sp,sp,32
    80002a86:	8082                	ret

0000000080002a88 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002a88:	7179                	addi	sp,sp,-48
    80002a8a:	f406                	sd	ra,40(sp)
    80002a8c:	f022                	sd	s0,32(sp)
    80002a8e:	ec26                	sd	s1,24(sp)
    80002a90:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002a92:	fd840593          	addi	a1,s0,-40
    80002a96:	4501                	li	a0,0
    80002a98:	eb5ff0ef          	jal	8000294c <argint>
  argint(1, &t);
    80002a9c:	fdc40593          	addi	a1,s0,-36
    80002aa0:	4505                	li	a0,1
    80002aa2:	eabff0ef          	jal	8000294c <argint>
  addr = myproc()->sz;
    80002aa6:	e29fe0ef          	jal	800018ce <myproc>
    80002aaa:	6524                	ld	s1,72(a0)

  if(t == SBRK_EAGER || n < 0) {
    80002aac:	fdc42703          	lw	a4,-36(s0)
    80002ab0:	4785                	li	a5,1
    80002ab2:	02f70163          	beq	a4,a5,80002ad4 <sys_sbrk+0x4c>
    80002ab6:	fd842783          	lw	a5,-40(s0)
    80002aba:	0007cd63          	bltz	a5,80002ad4 <sys_sbrk+0x4c>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
    80002abe:	97a6                	add	a5,a5,s1
    80002ac0:	0297e863          	bltu	a5,s1,80002af0 <sys_sbrk+0x68>
      return -1;
    myproc()->sz += n;
    80002ac4:	e0bfe0ef          	jal	800018ce <myproc>
    80002ac8:	fd842703          	lw	a4,-40(s0)
    80002acc:	653c                	ld	a5,72(a0)
    80002ace:	97ba                	add	a5,a5,a4
    80002ad0:	e53c                	sd	a5,72(a0)
    80002ad2:	a039                	j	80002ae0 <sys_sbrk+0x58>
    if(growproc(n) < 0) {
    80002ad4:	fd842503          	lw	a0,-40(s0)
    80002ad8:	9e8ff0ef          	jal	80001cc0 <growproc>
    80002adc:	00054863          	bltz	a0,80002aec <sys_sbrk+0x64>
  }
  return addr;
}
    80002ae0:	8526                	mv	a0,s1
    80002ae2:	70a2                	ld	ra,40(sp)
    80002ae4:	7402                	ld	s0,32(sp)
    80002ae6:	64e2                	ld	s1,24(sp)
    80002ae8:	6145                	addi	sp,sp,48
    80002aea:	8082                	ret
      return -1;
    80002aec:	54fd                	li	s1,-1
    80002aee:	bfcd                	j	80002ae0 <sys_sbrk+0x58>
      return -1;
    80002af0:	54fd                	li	s1,-1
    80002af2:	b7fd                	j	80002ae0 <sys_sbrk+0x58>

0000000080002af4 <sys_pause>:

uint64
sys_pause(void)
{
    80002af4:	7139                	addi	sp,sp,-64
    80002af6:	fc06                	sd	ra,56(sp)
    80002af8:	f822                	sd	s0,48(sp)
    80002afa:	f04a                	sd	s2,32(sp)
    80002afc:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002afe:	fcc40593          	addi	a1,s0,-52
    80002b02:	4501                	li	a0,0
    80002b04:	e49ff0ef          	jal	8000294c <argint>
  if(n < 0)
    80002b08:	fcc42783          	lw	a5,-52(s0)
    80002b0c:	0607c763          	bltz	a5,80002b7a <sys_pause+0x86>
    n = 0;
  acquire(&tickslock);
    80002b10:	00016517          	auipc	a0,0x16
    80002b14:	0c850513          	addi	a0,a0,200 # 80018bd8 <tickslock>
    80002b18:	8b6fe0ef          	jal	80000bce <acquire>
  ticks0 = ticks;
    80002b1c:	00007917          	auipc	s2,0x7
    80002b20:	78c92903          	lw	s2,1932(s2) # 8000a2a8 <ticks>
  while(ticks - ticks0 < n){
    80002b24:	fcc42783          	lw	a5,-52(s0)
    80002b28:	cf8d                	beqz	a5,80002b62 <sys_pause+0x6e>
    80002b2a:	f426                	sd	s1,40(sp)
    80002b2c:	ec4e                	sd	s3,24(sp)
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002b2e:	00016997          	auipc	s3,0x16
    80002b32:	0aa98993          	addi	s3,s3,170 # 80018bd8 <tickslock>
    80002b36:	00007497          	auipc	s1,0x7
    80002b3a:	77248493          	addi	s1,s1,1906 # 8000a2a8 <ticks>
    if(killed(myproc())){
    80002b3e:	d91fe0ef          	jal	800018ce <myproc>
    80002b42:	f30ff0ef          	jal	80002272 <killed>
    80002b46:	ed0d                	bnez	a0,80002b80 <sys_pause+0x8c>
    sleep(&ticks, &tickslock);
    80002b48:	85ce                	mv	a1,s3
    80002b4a:	8526                	mv	a0,s1
    80002b4c:	ceeff0ef          	jal	8000203a <sleep>
  while(ticks - ticks0 < n){
    80002b50:	409c                	lw	a5,0(s1)
    80002b52:	412787bb          	subw	a5,a5,s2
    80002b56:	fcc42703          	lw	a4,-52(s0)
    80002b5a:	fee7e2e3          	bltu	a5,a4,80002b3e <sys_pause+0x4a>
    80002b5e:	74a2                	ld	s1,40(sp)
    80002b60:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002b62:	00016517          	auipc	a0,0x16
    80002b66:	07650513          	addi	a0,a0,118 # 80018bd8 <tickslock>
    80002b6a:	8fcfe0ef          	jal	80000c66 <release>
  return 0;
    80002b6e:	4501                	li	a0,0
}
    80002b70:	70e2                	ld	ra,56(sp)
    80002b72:	7442                	ld	s0,48(sp)
    80002b74:	7902                	ld	s2,32(sp)
    80002b76:	6121                	addi	sp,sp,64
    80002b78:	8082                	ret
    n = 0;
    80002b7a:	fc042623          	sw	zero,-52(s0)
    80002b7e:	bf49                	j	80002b10 <sys_pause+0x1c>
      release(&tickslock);
    80002b80:	00016517          	auipc	a0,0x16
    80002b84:	05850513          	addi	a0,a0,88 # 80018bd8 <tickslock>
    80002b88:	8defe0ef          	jal	80000c66 <release>
      return -1;
    80002b8c:	557d                	li	a0,-1
    80002b8e:	74a2                	ld	s1,40(sp)
    80002b90:	69e2                	ld	s3,24(sp)
    80002b92:	bff9                	j	80002b70 <sys_pause+0x7c>

0000000080002b94 <sys_kill>:

uint64
sys_kill(void)
{
    80002b94:	1101                	addi	sp,sp,-32
    80002b96:	ec06                	sd	ra,24(sp)
    80002b98:	e822                	sd	s0,16(sp)
    80002b9a:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002b9c:	fec40593          	addi	a1,s0,-20
    80002ba0:	4501                	li	a0,0
    80002ba2:	dabff0ef          	jal	8000294c <argint>
  return kkill(pid);
    80002ba6:	fec42503          	lw	a0,-20(s0)
    80002baa:	e3eff0ef          	jal	800021e8 <kkill>
}
    80002bae:	60e2                	ld	ra,24(sp)
    80002bb0:	6442                	ld	s0,16(sp)
    80002bb2:	6105                	addi	sp,sp,32
    80002bb4:	8082                	ret

0000000080002bb6 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002bb6:	1101                	addi	sp,sp,-32
    80002bb8:	ec06                	sd	ra,24(sp)
    80002bba:	e822                	sd	s0,16(sp)
    80002bbc:	e426                	sd	s1,8(sp)
    80002bbe:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002bc0:	00016517          	auipc	a0,0x16
    80002bc4:	01850513          	addi	a0,a0,24 # 80018bd8 <tickslock>
    80002bc8:	806fe0ef          	jal	80000bce <acquire>
  xticks = ticks;
    80002bcc:	00007497          	auipc	s1,0x7
    80002bd0:	6dc4a483          	lw	s1,1756(s1) # 8000a2a8 <ticks>
  release(&tickslock);
    80002bd4:	00016517          	auipc	a0,0x16
    80002bd8:	00450513          	addi	a0,a0,4 # 80018bd8 <tickslock>
    80002bdc:	88afe0ef          	jal	80000c66 <release>
  return xticks;
}
    80002be0:	02049513          	slli	a0,s1,0x20
    80002be4:	9101                	srli	a0,a0,0x20
    80002be6:	60e2                	ld	ra,24(sp)
    80002be8:	6442                	ld	s0,16(sp)
    80002bea:	64a2                	ld	s1,8(sp)
    80002bec:	6105                	addi	sp,sp,32
    80002bee:	8082                	ret

0000000080002bf0 <sys_getreadcount>:

uint64
sys_getreadcount(void)
{
    80002bf0:	1101                	addi	sp,sp,-32
    80002bf2:	ec06                	sd	ra,24(sp)
    80002bf4:	e822                	sd	s0,16(sp)
    80002bf6:	e426                	sd	s1,8(sp)
    80002bf8:	1000                	addi	s0,sp,32
  uint64 count;

  acquire(&readcount.lock);
    80002bfa:	00020517          	auipc	a0,0x20
    80002bfe:	22650513          	addi	a0,a0,550 # 80022e20 <readcount>
    80002c02:	fcdfd0ef          	jal	80000bce <acquire>
  count = readcount.count;
    80002c06:	00020517          	auipc	a0,0x20
    80002c0a:	21a50513          	addi	a0,a0,538 # 80022e20 <readcount>
    80002c0e:	6d04                	ld	s1,24(a0)
  release(&readcount.lock);
    80002c10:	856fe0ef          	jal	80000c66 <release>
  return count;
}
    80002c14:	8526                	mv	a0,s1
    80002c16:	60e2                	ld	ra,24(sp)
    80002c18:	6442                	ld	s0,16(sp)
    80002c1a:	64a2                	ld	s1,8(sp)
    80002c1c:	6105                	addi	sp,sp,32
    80002c1e:	8082                	ret

0000000080002c20 <sys_setnice>:

uint64
sys_setnice(void)
{
    80002c20:	7179                	addi	sp,sp,-48
    80002c22:	f406                	sd	ra,40(sp)
    80002c24:	f022                	sd	s0,32(sp)
    80002c26:	ec26                	sd	s1,24(sp)
    80002c28:	1800                	addi	s0,sp,48
  int nice;
  struct proc *p = myproc();
    80002c2a:	ca5fe0ef          	jal	800018ce <myproc>
    80002c2e:	84aa                	mv	s1,a0

  argint(0, &nice);
    80002c30:	fdc40593          	addi	a1,s0,-36
    80002c34:	4501                	li	a0,0
    80002c36:	d17ff0ef          	jal	8000294c <argint>
  
  // Clamp nice value to valid range [-20, 19]
  if(nice < -20) nice = -20;
    80002c3a:	fdc42783          	lw	a5,-36(s0)
    80002c3e:	5731                	li	a4,-20
    80002c40:	02e7d963          	bge	a5,a4,80002c72 <sys_setnice+0x52>
    80002c44:	57b1                	li	a5,-20
    80002c46:	fcf42e23          	sw	a5,-36(s0)
  if(nice > 19) nice = 19;
  
  acquire(&p->lock);
    80002c4a:	8526                	mv	a0,s1
    80002c4c:	f83fd0ef          	jal	80000bce <acquire>
  p->nice = nice;
    80002c50:	fdc42503          	lw	a0,-36(s0)
    80002c54:	16a4a823          	sw	a0,368(s1)
  p->weight = calculate_weight(nice);
    80002c58:	d7dfe0ef          	jal	800019d4 <calculate_weight>
    80002c5c:	18a4b023          	sd	a0,384(s1)
  release(&p->lock);
    80002c60:	8526                	mv	a0,s1
    80002c62:	804fe0ef          	jal	80000c66 <release>
  
  return 0;
}
    80002c66:	4501                	li	a0,0
    80002c68:	70a2                	ld	ra,40(sp)
    80002c6a:	7402                	ld	s0,32(sp)
    80002c6c:	64e2                	ld	s1,24(sp)
    80002c6e:	6145                	addi	sp,sp,48
    80002c70:	8082                	ret
  if(nice > 19) nice = 19;
    80002c72:	474d                	li	a4,19
    80002c74:	fcf75be3          	bge	a4,a5,80002c4a <sys_setnice+0x2a>
    80002c78:	47cd                	li	a5,19
    80002c7a:	fcf42e23          	sw	a5,-36(s0)
    80002c7e:	b7f1                	j	80002c4a <sys_setnice+0x2a>

0000000080002c80 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002c80:	7179                	addi	sp,sp,-48
    80002c82:	f406                	sd	ra,40(sp)
    80002c84:	f022                	sd	s0,32(sp)
    80002c86:	ec26                	sd	s1,24(sp)
    80002c88:	e84a                	sd	s2,16(sp)
    80002c8a:	e44e                	sd	s3,8(sp)
    80002c8c:	e052                	sd	s4,0(sp)
    80002c8e:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002c90:	00004597          	auipc	a1,0x4
    80002c94:	73058593          	addi	a1,a1,1840 # 800073c0 <etext+0x3c0>
    80002c98:	00016517          	auipc	a0,0x16
    80002c9c:	f5850513          	addi	a0,a0,-168 # 80018bf0 <bcache>
    80002ca0:	eaffd0ef          	jal	80000b4e <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002ca4:	0001e797          	auipc	a5,0x1e
    80002ca8:	f4c78793          	addi	a5,a5,-180 # 80020bf0 <bcache+0x8000>
    80002cac:	0001e717          	auipc	a4,0x1e
    80002cb0:	1ac70713          	addi	a4,a4,428 # 80020e58 <bcache+0x8268>
    80002cb4:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002cb8:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002cbc:	00016497          	auipc	s1,0x16
    80002cc0:	f4c48493          	addi	s1,s1,-180 # 80018c08 <bcache+0x18>
    b->next = bcache.head.next;
    80002cc4:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002cc6:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002cc8:	00004a17          	auipc	s4,0x4
    80002ccc:	700a0a13          	addi	s4,s4,1792 # 800073c8 <etext+0x3c8>
    b->next = bcache.head.next;
    80002cd0:	2b893783          	ld	a5,696(s2)
    80002cd4:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002cd6:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002cda:	85d2                	mv	a1,s4
    80002cdc:	01048513          	addi	a0,s1,16
    80002ce0:	322010ef          	jal	80004002 <initsleeplock>
    bcache.head.next->prev = b;
    80002ce4:	2b893783          	ld	a5,696(s2)
    80002ce8:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002cea:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002cee:	45848493          	addi	s1,s1,1112
    80002cf2:	fd349fe3          	bne	s1,s3,80002cd0 <binit+0x50>
  }
}
    80002cf6:	70a2                	ld	ra,40(sp)
    80002cf8:	7402                	ld	s0,32(sp)
    80002cfa:	64e2                	ld	s1,24(sp)
    80002cfc:	6942                	ld	s2,16(sp)
    80002cfe:	69a2                	ld	s3,8(sp)
    80002d00:	6a02                	ld	s4,0(sp)
    80002d02:	6145                	addi	sp,sp,48
    80002d04:	8082                	ret

0000000080002d06 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002d06:	7179                	addi	sp,sp,-48
    80002d08:	f406                	sd	ra,40(sp)
    80002d0a:	f022                	sd	s0,32(sp)
    80002d0c:	ec26                	sd	s1,24(sp)
    80002d0e:	e84a                	sd	s2,16(sp)
    80002d10:	e44e                	sd	s3,8(sp)
    80002d12:	1800                	addi	s0,sp,48
    80002d14:	892a                	mv	s2,a0
    80002d16:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002d18:	00016517          	auipc	a0,0x16
    80002d1c:	ed850513          	addi	a0,a0,-296 # 80018bf0 <bcache>
    80002d20:	eaffd0ef          	jal	80000bce <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002d24:	0001e497          	auipc	s1,0x1e
    80002d28:	1844b483          	ld	s1,388(s1) # 80020ea8 <bcache+0x82b8>
    80002d2c:	0001e797          	auipc	a5,0x1e
    80002d30:	12c78793          	addi	a5,a5,300 # 80020e58 <bcache+0x8268>
    80002d34:	02f48b63          	beq	s1,a5,80002d6a <bread+0x64>
    80002d38:	873e                	mv	a4,a5
    80002d3a:	a021                	j	80002d42 <bread+0x3c>
    80002d3c:	68a4                	ld	s1,80(s1)
    80002d3e:	02e48663          	beq	s1,a4,80002d6a <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80002d42:	449c                	lw	a5,8(s1)
    80002d44:	ff279ce3          	bne	a5,s2,80002d3c <bread+0x36>
    80002d48:	44dc                	lw	a5,12(s1)
    80002d4a:	ff3799e3          	bne	a5,s3,80002d3c <bread+0x36>
      b->refcnt++;
    80002d4e:	40bc                	lw	a5,64(s1)
    80002d50:	2785                	addiw	a5,a5,1
    80002d52:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002d54:	00016517          	auipc	a0,0x16
    80002d58:	e9c50513          	addi	a0,a0,-356 # 80018bf0 <bcache>
    80002d5c:	f0bfd0ef          	jal	80000c66 <release>
      acquiresleep(&b->lock);
    80002d60:	01048513          	addi	a0,s1,16
    80002d64:	2d4010ef          	jal	80004038 <acquiresleep>
      return b;
    80002d68:	a889                	j	80002dba <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002d6a:	0001e497          	auipc	s1,0x1e
    80002d6e:	1364b483          	ld	s1,310(s1) # 80020ea0 <bcache+0x82b0>
    80002d72:	0001e797          	auipc	a5,0x1e
    80002d76:	0e678793          	addi	a5,a5,230 # 80020e58 <bcache+0x8268>
    80002d7a:	00f48863          	beq	s1,a5,80002d8a <bread+0x84>
    80002d7e:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80002d80:	40bc                	lw	a5,64(s1)
    80002d82:	cb91                	beqz	a5,80002d96 <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002d84:	64a4                	ld	s1,72(s1)
    80002d86:	fee49de3          	bne	s1,a4,80002d80 <bread+0x7a>
  panic("bget: no buffers");
    80002d8a:	00004517          	auipc	a0,0x4
    80002d8e:	64650513          	addi	a0,a0,1606 # 800073d0 <etext+0x3d0>
    80002d92:	a4ffd0ef          	jal	800007e0 <panic>
      b->dev = dev;
    80002d96:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002d9a:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002d9e:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002da2:	4785                	li	a5,1
    80002da4:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002da6:	00016517          	auipc	a0,0x16
    80002daa:	e4a50513          	addi	a0,a0,-438 # 80018bf0 <bcache>
    80002dae:	eb9fd0ef          	jal	80000c66 <release>
      acquiresleep(&b->lock);
    80002db2:	01048513          	addi	a0,s1,16
    80002db6:	282010ef          	jal	80004038 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002dba:	409c                	lw	a5,0(s1)
    80002dbc:	cb89                	beqz	a5,80002dce <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002dbe:	8526                	mv	a0,s1
    80002dc0:	70a2                	ld	ra,40(sp)
    80002dc2:	7402                	ld	s0,32(sp)
    80002dc4:	64e2                	ld	s1,24(sp)
    80002dc6:	6942                	ld	s2,16(sp)
    80002dc8:	69a2                	ld	s3,8(sp)
    80002dca:	6145                	addi	sp,sp,48
    80002dcc:	8082                	ret
    virtio_disk_rw(b, 0);
    80002dce:	4581                	li	a1,0
    80002dd0:	8526                	mv	a0,s1
    80002dd2:	2ff020ef          	jal	800058d0 <virtio_disk_rw>
    b->valid = 1;
    80002dd6:	4785                	li	a5,1
    80002dd8:	c09c                	sw	a5,0(s1)
  return b;
    80002dda:	b7d5                	j	80002dbe <bread+0xb8>

0000000080002ddc <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002ddc:	1101                	addi	sp,sp,-32
    80002dde:	ec06                	sd	ra,24(sp)
    80002de0:	e822                	sd	s0,16(sp)
    80002de2:	e426                	sd	s1,8(sp)
    80002de4:	1000                	addi	s0,sp,32
    80002de6:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002de8:	0541                	addi	a0,a0,16
    80002dea:	2cc010ef          	jal	800040b6 <holdingsleep>
    80002dee:	c911                	beqz	a0,80002e02 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002df0:	4585                	li	a1,1
    80002df2:	8526                	mv	a0,s1
    80002df4:	2dd020ef          	jal	800058d0 <virtio_disk_rw>
}
    80002df8:	60e2                	ld	ra,24(sp)
    80002dfa:	6442                	ld	s0,16(sp)
    80002dfc:	64a2                	ld	s1,8(sp)
    80002dfe:	6105                	addi	sp,sp,32
    80002e00:	8082                	ret
    panic("bwrite");
    80002e02:	00004517          	auipc	a0,0x4
    80002e06:	5e650513          	addi	a0,a0,1510 # 800073e8 <etext+0x3e8>
    80002e0a:	9d7fd0ef          	jal	800007e0 <panic>

0000000080002e0e <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002e0e:	1101                	addi	sp,sp,-32
    80002e10:	ec06                	sd	ra,24(sp)
    80002e12:	e822                	sd	s0,16(sp)
    80002e14:	e426                	sd	s1,8(sp)
    80002e16:	e04a                	sd	s2,0(sp)
    80002e18:	1000                	addi	s0,sp,32
    80002e1a:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002e1c:	01050913          	addi	s2,a0,16
    80002e20:	854a                	mv	a0,s2
    80002e22:	294010ef          	jal	800040b6 <holdingsleep>
    80002e26:	c135                	beqz	a0,80002e8a <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80002e28:	854a                	mv	a0,s2
    80002e2a:	254010ef          	jal	8000407e <releasesleep>

  acquire(&bcache.lock);
    80002e2e:	00016517          	auipc	a0,0x16
    80002e32:	dc250513          	addi	a0,a0,-574 # 80018bf0 <bcache>
    80002e36:	d99fd0ef          	jal	80000bce <acquire>
  b->refcnt--;
    80002e3a:	40bc                	lw	a5,64(s1)
    80002e3c:	37fd                	addiw	a5,a5,-1
    80002e3e:	0007871b          	sext.w	a4,a5
    80002e42:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002e44:	e71d                	bnez	a4,80002e72 <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002e46:	68b8                	ld	a4,80(s1)
    80002e48:	64bc                	ld	a5,72(s1)
    80002e4a:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002e4c:	68b8                	ld	a4,80(s1)
    80002e4e:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002e50:	0001e797          	auipc	a5,0x1e
    80002e54:	da078793          	addi	a5,a5,-608 # 80020bf0 <bcache+0x8000>
    80002e58:	2b87b703          	ld	a4,696(a5)
    80002e5c:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002e5e:	0001e717          	auipc	a4,0x1e
    80002e62:	ffa70713          	addi	a4,a4,-6 # 80020e58 <bcache+0x8268>
    80002e66:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002e68:	2b87b703          	ld	a4,696(a5)
    80002e6c:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002e6e:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80002e72:	00016517          	auipc	a0,0x16
    80002e76:	d7e50513          	addi	a0,a0,-642 # 80018bf0 <bcache>
    80002e7a:	dedfd0ef          	jal	80000c66 <release>
}
    80002e7e:	60e2                	ld	ra,24(sp)
    80002e80:	6442                	ld	s0,16(sp)
    80002e82:	64a2                	ld	s1,8(sp)
    80002e84:	6902                	ld	s2,0(sp)
    80002e86:	6105                	addi	sp,sp,32
    80002e88:	8082                	ret
    panic("brelse");
    80002e8a:	00004517          	auipc	a0,0x4
    80002e8e:	56650513          	addi	a0,a0,1382 # 800073f0 <etext+0x3f0>
    80002e92:	94ffd0ef          	jal	800007e0 <panic>

0000000080002e96 <bpin>:

void
bpin(struct buf *b) {
    80002e96:	1101                	addi	sp,sp,-32
    80002e98:	ec06                	sd	ra,24(sp)
    80002e9a:	e822                	sd	s0,16(sp)
    80002e9c:	e426                	sd	s1,8(sp)
    80002e9e:	1000                	addi	s0,sp,32
    80002ea0:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002ea2:	00016517          	auipc	a0,0x16
    80002ea6:	d4e50513          	addi	a0,a0,-690 # 80018bf0 <bcache>
    80002eaa:	d25fd0ef          	jal	80000bce <acquire>
  b->refcnt++;
    80002eae:	40bc                	lw	a5,64(s1)
    80002eb0:	2785                	addiw	a5,a5,1
    80002eb2:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002eb4:	00016517          	auipc	a0,0x16
    80002eb8:	d3c50513          	addi	a0,a0,-708 # 80018bf0 <bcache>
    80002ebc:	dabfd0ef          	jal	80000c66 <release>
}
    80002ec0:	60e2                	ld	ra,24(sp)
    80002ec2:	6442                	ld	s0,16(sp)
    80002ec4:	64a2                	ld	s1,8(sp)
    80002ec6:	6105                	addi	sp,sp,32
    80002ec8:	8082                	ret

0000000080002eca <bunpin>:

void
bunpin(struct buf *b) {
    80002eca:	1101                	addi	sp,sp,-32
    80002ecc:	ec06                	sd	ra,24(sp)
    80002ece:	e822                	sd	s0,16(sp)
    80002ed0:	e426                	sd	s1,8(sp)
    80002ed2:	1000                	addi	s0,sp,32
    80002ed4:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002ed6:	00016517          	auipc	a0,0x16
    80002eda:	d1a50513          	addi	a0,a0,-742 # 80018bf0 <bcache>
    80002ede:	cf1fd0ef          	jal	80000bce <acquire>
  b->refcnt--;
    80002ee2:	40bc                	lw	a5,64(s1)
    80002ee4:	37fd                	addiw	a5,a5,-1
    80002ee6:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002ee8:	00016517          	auipc	a0,0x16
    80002eec:	d0850513          	addi	a0,a0,-760 # 80018bf0 <bcache>
    80002ef0:	d77fd0ef          	jal	80000c66 <release>
}
    80002ef4:	60e2                	ld	ra,24(sp)
    80002ef6:	6442                	ld	s0,16(sp)
    80002ef8:	64a2                	ld	s1,8(sp)
    80002efa:	6105                	addi	sp,sp,32
    80002efc:	8082                	ret

0000000080002efe <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002efe:	1101                	addi	sp,sp,-32
    80002f00:	ec06                	sd	ra,24(sp)
    80002f02:	e822                	sd	s0,16(sp)
    80002f04:	e426                	sd	s1,8(sp)
    80002f06:	e04a                	sd	s2,0(sp)
    80002f08:	1000                	addi	s0,sp,32
    80002f0a:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002f0c:	00d5d59b          	srliw	a1,a1,0xd
    80002f10:	0001e797          	auipc	a5,0x1e
    80002f14:	3bc7a783          	lw	a5,956(a5) # 800212cc <sb+0x1c>
    80002f18:	9dbd                	addw	a1,a1,a5
    80002f1a:	dedff0ef          	jal	80002d06 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002f1e:	0074f713          	andi	a4,s1,7
    80002f22:	4785                	li	a5,1
    80002f24:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    80002f28:	14ce                	slli	s1,s1,0x33
    80002f2a:	90d9                	srli	s1,s1,0x36
    80002f2c:	00950733          	add	a4,a0,s1
    80002f30:	05874703          	lbu	a4,88(a4)
    80002f34:	00e7f6b3          	and	a3,a5,a4
    80002f38:	c29d                	beqz	a3,80002f5e <bfree+0x60>
    80002f3a:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80002f3c:	94aa                	add	s1,s1,a0
    80002f3e:	fff7c793          	not	a5,a5
    80002f42:	8f7d                	and	a4,a4,a5
    80002f44:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80002f48:	7f9000ef          	jal	80003f40 <log_write>
  brelse(bp);
    80002f4c:	854a                	mv	a0,s2
    80002f4e:	ec1ff0ef          	jal	80002e0e <brelse>
}
    80002f52:	60e2                	ld	ra,24(sp)
    80002f54:	6442                	ld	s0,16(sp)
    80002f56:	64a2                	ld	s1,8(sp)
    80002f58:	6902                	ld	s2,0(sp)
    80002f5a:	6105                	addi	sp,sp,32
    80002f5c:	8082                	ret
    panic("freeing free block");
    80002f5e:	00004517          	auipc	a0,0x4
    80002f62:	49a50513          	addi	a0,a0,1178 # 800073f8 <etext+0x3f8>
    80002f66:	87bfd0ef          	jal	800007e0 <panic>

0000000080002f6a <balloc>:
{
    80002f6a:	711d                	addi	sp,sp,-96
    80002f6c:	ec86                	sd	ra,88(sp)
    80002f6e:	e8a2                	sd	s0,80(sp)
    80002f70:	e4a6                	sd	s1,72(sp)
    80002f72:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80002f74:	0001e797          	auipc	a5,0x1e
    80002f78:	3407a783          	lw	a5,832(a5) # 800212b4 <sb+0x4>
    80002f7c:	0e078f63          	beqz	a5,8000307a <balloc+0x110>
    80002f80:	e0ca                	sd	s2,64(sp)
    80002f82:	fc4e                	sd	s3,56(sp)
    80002f84:	f852                	sd	s4,48(sp)
    80002f86:	f456                	sd	s5,40(sp)
    80002f88:	f05a                	sd	s6,32(sp)
    80002f8a:	ec5e                	sd	s7,24(sp)
    80002f8c:	e862                	sd	s8,16(sp)
    80002f8e:	e466                	sd	s9,8(sp)
    80002f90:	8baa                	mv	s7,a0
    80002f92:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80002f94:	0001eb17          	auipc	s6,0x1e
    80002f98:	31cb0b13          	addi	s6,s6,796 # 800212b0 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002f9c:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    80002f9e:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002fa0:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80002fa2:	6c89                	lui	s9,0x2
    80002fa4:	a0b5                	j	80003010 <balloc+0xa6>
        bp->data[bi/8] |= m;  // Mark block in use.
    80002fa6:	97ca                	add	a5,a5,s2
    80002fa8:	8e55                	or	a2,a2,a3
    80002faa:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80002fae:	854a                	mv	a0,s2
    80002fb0:	791000ef          	jal	80003f40 <log_write>
        brelse(bp);
    80002fb4:	854a                	mv	a0,s2
    80002fb6:	e59ff0ef          	jal	80002e0e <brelse>
  bp = bread(dev, bno);
    80002fba:	85a6                	mv	a1,s1
    80002fbc:	855e                	mv	a0,s7
    80002fbe:	d49ff0ef          	jal	80002d06 <bread>
    80002fc2:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002fc4:	40000613          	li	a2,1024
    80002fc8:	4581                	li	a1,0
    80002fca:	05850513          	addi	a0,a0,88
    80002fce:	cd5fd0ef          	jal	80000ca2 <memset>
  log_write(bp);
    80002fd2:	854a                	mv	a0,s2
    80002fd4:	76d000ef          	jal	80003f40 <log_write>
  brelse(bp);
    80002fd8:	854a                	mv	a0,s2
    80002fda:	e35ff0ef          	jal	80002e0e <brelse>
}
    80002fde:	6906                	ld	s2,64(sp)
    80002fe0:	79e2                	ld	s3,56(sp)
    80002fe2:	7a42                	ld	s4,48(sp)
    80002fe4:	7aa2                	ld	s5,40(sp)
    80002fe6:	7b02                	ld	s6,32(sp)
    80002fe8:	6be2                	ld	s7,24(sp)
    80002fea:	6c42                	ld	s8,16(sp)
    80002fec:	6ca2                	ld	s9,8(sp)
}
    80002fee:	8526                	mv	a0,s1
    80002ff0:	60e6                	ld	ra,88(sp)
    80002ff2:	6446                	ld	s0,80(sp)
    80002ff4:	64a6                	ld	s1,72(sp)
    80002ff6:	6125                	addi	sp,sp,96
    80002ff8:	8082                	ret
    brelse(bp);
    80002ffa:	854a                	mv	a0,s2
    80002ffc:	e13ff0ef          	jal	80002e0e <brelse>
  for(b = 0; b < sb.size; b += BPB){
    80003000:	015c87bb          	addw	a5,s9,s5
    80003004:	00078a9b          	sext.w	s5,a5
    80003008:	004b2703          	lw	a4,4(s6)
    8000300c:	04eaff63          	bgeu	s5,a4,8000306a <balloc+0x100>
    bp = bread(dev, BBLOCK(b, sb));
    80003010:	41fad79b          	sraiw	a5,s5,0x1f
    80003014:	0137d79b          	srliw	a5,a5,0x13
    80003018:	015787bb          	addw	a5,a5,s5
    8000301c:	40d7d79b          	sraiw	a5,a5,0xd
    80003020:	01cb2583          	lw	a1,28(s6)
    80003024:	9dbd                	addw	a1,a1,a5
    80003026:	855e                	mv	a0,s7
    80003028:	cdfff0ef          	jal	80002d06 <bread>
    8000302c:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000302e:	004b2503          	lw	a0,4(s6)
    80003032:	000a849b          	sext.w	s1,s5
    80003036:	8762                	mv	a4,s8
    80003038:	fca4f1e3          	bgeu	s1,a0,80002ffa <balloc+0x90>
      m = 1 << (bi % 8);
    8000303c:	00777693          	andi	a3,a4,7
    80003040:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80003044:	41f7579b          	sraiw	a5,a4,0x1f
    80003048:	01d7d79b          	srliw	a5,a5,0x1d
    8000304c:	9fb9                	addw	a5,a5,a4
    8000304e:	4037d79b          	sraiw	a5,a5,0x3
    80003052:	00f90633          	add	a2,s2,a5
    80003056:	05864603          	lbu	a2,88(a2)
    8000305a:	00c6f5b3          	and	a1,a3,a2
    8000305e:	d5a1                	beqz	a1,80002fa6 <balloc+0x3c>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003060:	2705                	addiw	a4,a4,1
    80003062:	2485                	addiw	s1,s1,1
    80003064:	fd471ae3          	bne	a4,s4,80003038 <balloc+0xce>
    80003068:	bf49                	j	80002ffa <balloc+0x90>
    8000306a:	6906                	ld	s2,64(sp)
    8000306c:	79e2                	ld	s3,56(sp)
    8000306e:	7a42                	ld	s4,48(sp)
    80003070:	7aa2                	ld	s5,40(sp)
    80003072:	7b02                	ld	s6,32(sp)
    80003074:	6be2                	ld	s7,24(sp)
    80003076:	6c42                	ld	s8,16(sp)
    80003078:	6ca2                	ld	s9,8(sp)
  printf("balloc: out of blocks\n");
    8000307a:	00004517          	auipc	a0,0x4
    8000307e:	39650513          	addi	a0,a0,918 # 80007410 <etext+0x410>
    80003082:	c78fd0ef          	jal	800004fa <printf>
  return 0;
    80003086:	4481                	li	s1,0
    80003088:	b79d                	j	80002fee <balloc+0x84>

000000008000308a <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    8000308a:	7179                	addi	sp,sp,-48
    8000308c:	f406                	sd	ra,40(sp)
    8000308e:	f022                	sd	s0,32(sp)
    80003090:	ec26                	sd	s1,24(sp)
    80003092:	e84a                	sd	s2,16(sp)
    80003094:	e44e                	sd	s3,8(sp)
    80003096:	1800                	addi	s0,sp,48
    80003098:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    8000309a:	47ad                	li	a5,11
    8000309c:	02b7e663          	bltu	a5,a1,800030c8 <bmap+0x3e>
    if((addr = ip->addrs[bn]) == 0){
    800030a0:	02059793          	slli	a5,a1,0x20
    800030a4:	01e7d593          	srli	a1,a5,0x1e
    800030a8:	00b504b3          	add	s1,a0,a1
    800030ac:	0504a903          	lw	s2,80(s1)
    800030b0:	06091a63          	bnez	s2,80003124 <bmap+0x9a>
      addr = balloc(ip->dev);
    800030b4:	4108                	lw	a0,0(a0)
    800030b6:	eb5ff0ef          	jal	80002f6a <balloc>
    800030ba:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    800030be:	06090363          	beqz	s2,80003124 <bmap+0x9a>
        return 0;
      ip->addrs[bn] = addr;
    800030c2:	0524a823          	sw	s2,80(s1)
    800030c6:	a8b9                	j	80003124 <bmap+0x9a>
    }
    return addr;
  }
  bn -= NDIRECT;
    800030c8:	ff45849b          	addiw	s1,a1,-12
    800030cc:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    800030d0:	0ff00793          	li	a5,255
    800030d4:	06e7ee63          	bltu	a5,a4,80003150 <bmap+0xc6>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    800030d8:	08052903          	lw	s2,128(a0)
    800030dc:	00091d63          	bnez	s2,800030f6 <bmap+0x6c>
      addr = balloc(ip->dev);
    800030e0:	4108                	lw	a0,0(a0)
    800030e2:	e89ff0ef          	jal	80002f6a <balloc>
    800030e6:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    800030ea:	02090d63          	beqz	s2,80003124 <bmap+0x9a>
    800030ee:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    800030f0:	0929a023          	sw	s2,128(s3)
    800030f4:	a011                	j	800030f8 <bmap+0x6e>
    800030f6:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    800030f8:	85ca                	mv	a1,s2
    800030fa:	0009a503          	lw	a0,0(s3)
    800030fe:	c09ff0ef          	jal	80002d06 <bread>
    80003102:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    80003104:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    80003108:	02049713          	slli	a4,s1,0x20
    8000310c:	01e75593          	srli	a1,a4,0x1e
    80003110:	00b784b3          	add	s1,a5,a1
    80003114:	0004a903          	lw	s2,0(s1)
    80003118:	00090e63          	beqz	s2,80003134 <bmap+0xaa>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    8000311c:	8552                	mv	a0,s4
    8000311e:	cf1ff0ef          	jal	80002e0e <brelse>
    return addr;
    80003122:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003124:	854a                	mv	a0,s2
    80003126:	70a2                	ld	ra,40(sp)
    80003128:	7402                	ld	s0,32(sp)
    8000312a:	64e2                	ld	s1,24(sp)
    8000312c:	6942                	ld	s2,16(sp)
    8000312e:	69a2                	ld	s3,8(sp)
    80003130:	6145                	addi	sp,sp,48
    80003132:	8082                	ret
      addr = balloc(ip->dev);
    80003134:	0009a503          	lw	a0,0(s3)
    80003138:	e33ff0ef          	jal	80002f6a <balloc>
    8000313c:	0005091b          	sext.w	s2,a0
      if(addr){
    80003140:	fc090ee3          	beqz	s2,8000311c <bmap+0x92>
        a[bn] = addr;
    80003144:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    80003148:	8552                	mv	a0,s4
    8000314a:	5f7000ef          	jal	80003f40 <log_write>
    8000314e:	b7f9                	j	8000311c <bmap+0x92>
    80003150:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003152:	00004517          	auipc	a0,0x4
    80003156:	2d650513          	addi	a0,a0,726 # 80007428 <etext+0x428>
    8000315a:	e86fd0ef          	jal	800007e0 <panic>

000000008000315e <iget>:
{
    8000315e:	7179                	addi	sp,sp,-48
    80003160:	f406                	sd	ra,40(sp)
    80003162:	f022                	sd	s0,32(sp)
    80003164:	ec26                	sd	s1,24(sp)
    80003166:	e84a                	sd	s2,16(sp)
    80003168:	e44e                	sd	s3,8(sp)
    8000316a:	e052                	sd	s4,0(sp)
    8000316c:	1800                	addi	s0,sp,48
    8000316e:	89aa                	mv	s3,a0
    80003170:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80003172:	0001e517          	auipc	a0,0x1e
    80003176:	15e50513          	addi	a0,a0,350 # 800212d0 <itable>
    8000317a:	a55fd0ef          	jal	80000bce <acquire>
  empty = 0;
    8000317e:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80003180:	0001e497          	auipc	s1,0x1e
    80003184:	16848493          	addi	s1,s1,360 # 800212e8 <itable+0x18>
    80003188:	00020697          	auipc	a3,0x20
    8000318c:	bf068693          	addi	a3,a3,-1040 # 80022d78 <log>
    80003190:	a039                	j	8000319e <iget+0x40>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80003192:	02090963          	beqz	s2,800031c4 <iget+0x66>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80003196:	08848493          	addi	s1,s1,136
    8000319a:	02d48863          	beq	s1,a3,800031ca <iget+0x6c>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    8000319e:	449c                	lw	a5,8(s1)
    800031a0:	fef059e3          	blez	a5,80003192 <iget+0x34>
    800031a4:	4098                	lw	a4,0(s1)
    800031a6:	ff3716e3          	bne	a4,s3,80003192 <iget+0x34>
    800031aa:	40d8                	lw	a4,4(s1)
    800031ac:	ff4713e3          	bne	a4,s4,80003192 <iget+0x34>
      ip->ref++;
    800031b0:	2785                	addiw	a5,a5,1
    800031b2:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800031b4:	0001e517          	auipc	a0,0x1e
    800031b8:	11c50513          	addi	a0,a0,284 # 800212d0 <itable>
    800031bc:	aabfd0ef          	jal	80000c66 <release>
      return ip;
    800031c0:	8926                	mv	s2,s1
    800031c2:	a02d                	j	800031ec <iget+0x8e>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800031c4:	fbe9                	bnez	a5,80003196 <iget+0x38>
      empty = ip;
    800031c6:	8926                	mv	s2,s1
    800031c8:	b7f9                	j	80003196 <iget+0x38>
  if(empty == 0)
    800031ca:	02090a63          	beqz	s2,800031fe <iget+0xa0>
  ip->dev = dev;
    800031ce:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    800031d2:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    800031d6:	4785                	li	a5,1
    800031d8:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    800031dc:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    800031e0:	0001e517          	auipc	a0,0x1e
    800031e4:	0f050513          	addi	a0,a0,240 # 800212d0 <itable>
    800031e8:	a7ffd0ef          	jal	80000c66 <release>
}
    800031ec:	854a                	mv	a0,s2
    800031ee:	70a2                	ld	ra,40(sp)
    800031f0:	7402                	ld	s0,32(sp)
    800031f2:	64e2                	ld	s1,24(sp)
    800031f4:	6942                	ld	s2,16(sp)
    800031f6:	69a2                	ld	s3,8(sp)
    800031f8:	6a02                	ld	s4,0(sp)
    800031fa:	6145                	addi	sp,sp,48
    800031fc:	8082                	ret
    panic("iget: no inodes");
    800031fe:	00004517          	auipc	a0,0x4
    80003202:	24250513          	addi	a0,a0,578 # 80007440 <etext+0x440>
    80003206:	ddafd0ef          	jal	800007e0 <panic>

000000008000320a <iinit>:
{
    8000320a:	7179                	addi	sp,sp,-48
    8000320c:	f406                	sd	ra,40(sp)
    8000320e:	f022                	sd	s0,32(sp)
    80003210:	ec26                	sd	s1,24(sp)
    80003212:	e84a                	sd	s2,16(sp)
    80003214:	e44e                	sd	s3,8(sp)
    80003216:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003218:	00004597          	auipc	a1,0x4
    8000321c:	23858593          	addi	a1,a1,568 # 80007450 <etext+0x450>
    80003220:	0001e517          	auipc	a0,0x1e
    80003224:	0b050513          	addi	a0,a0,176 # 800212d0 <itable>
    80003228:	927fd0ef          	jal	80000b4e <initlock>
  for(i = 0; i < NINODE; i++) {
    8000322c:	0001e497          	auipc	s1,0x1e
    80003230:	0cc48493          	addi	s1,s1,204 # 800212f8 <itable+0x28>
    80003234:	00020997          	auipc	s3,0x20
    80003238:	b5498993          	addi	s3,s3,-1196 # 80022d88 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    8000323c:	00004917          	auipc	s2,0x4
    80003240:	21c90913          	addi	s2,s2,540 # 80007458 <etext+0x458>
    80003244:	85ca                	mv	a1,s2
    80003246:	8526                	mv	a0,s1
    80003248:	5bb000ef          	jal	80004002 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    8000324c:	08848493          	addi	s1,s1,136
    80003250:	ff349ae3          	bne	s1,s3,80003244 <iinit+0x3a>
}
    80003254:	70a2                	ld	ra,40(sp)
    80003256:	7402                	ld	s0,32(sp)
    80003258:	64e2                	ld	s1,24(sp)
    8000325a:	6942                	ld	s2,16(sp)
    8000325c:	69a2                	ld	s3,8(sp)
    8000325e:	6145                	addi	sp,sp,48
    80003260:	8082                	ret

0000000080003262 <ialloc>:
{
    80003262:	7139                	addi	sp,sp,-64
    80003264:	fc06                	sd	ra,56(sp)
    80003266:	f822                	sd	s0,48(sp)
    80003268:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    8000326a:	0001e717          	auipc	a4,0x1e
    8000326e:	05272703          	lw	a4,82(a4) # 800212bc <sb+0xc>
    80003272:	4785                	li	a5,1
    80003274:	06e7f063          	bgeu	a5,a4,800032d4 <ialloc+0x72>
    80003278:	f426                	sd	s1,40(sp)
    8000327a:	f04a                	sd	s2,32(sp)
    8000327c:	ec4e                	sd	s3,24(sp)
    8000327e:	e852                	sd	s4,16(sp)
    80003280:	e456                	sd	s5,8(sp)
    80003282:	e05a                	sd	s6,0(sp)
    80003284:	8aaa                	mv	s5,a0
    80003286:	8b2e                	mv	s6,a1
    80003288:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    8000328a:	0001ea17          	auipc	s4,0x1e
    8000328e:	026a0a13          	addi	s4,s4,38 # 800212b0 <sb>
    80003292:	00495593          	srli	a1,s2,0x4
    80003296:	018a2783          	lw	a5,24(s4)
    8000329a:	9dbd                	addw	a1,a1,a5
    8000329c:	8556                	mv	a0,s5
    8000329e:	a69ff0ef          	jal	80002d06 <bread>
    800032a2:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    800032a4:	05850993          	addi	s3,a0,88
    800032a8:	00f97793          	andi	a5,s2,15
    800032ac:	079a                	slli	a5,a5,0x6
    800032ae:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    800032b0:	00099783          	lh	a5,0(s3)
    800032b4:	cb9d                	beqz	a5,800032ea <ialloc+0x88>
    brelse(bp);
    800032b6:	b59ff0ef          	jal	80002e0e <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    800032ba:	0905                	addi	s2,s2,1
    800032bc:	00ca2703          	lw	a4,12(s4)
    800032c0:	0009079b          	sext.w	a5,s2
    800032c4:	fce7e7e3          	bltu	a5,a4,80003292 <ialloc+0x30>
    800032c8:	74a2                	ld	s1,40(sp)
    800032ca:	7902                	ld	s2,32(sp)
    800032cc:	69e2                	ld	s3,24(sp)
    800032ce:	6a42                	ld	s4,16(sp)
    800032d0:	6aa2                	ld	s5,8(sp)
    800032d2:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    800032d4:	00004517          	auipc	a0,0x4
    800032d8:	18c50513          	addi	a0,a0,396 # 80007460 <etext+0x460>
    800032dc:	a1efd0ef          	jal	800004fa <printf>
  return 0;
    800032e0:	4501                	li	a0,0
}
    800032e2:	70e2                	ld	ra,56(sp)
    800032e4:	7442                	ld	s0,48(sp)
    800032e6:	6121                	addi	sp,sp,64
    800032e8:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    800032ea:	04000613          	li	a2,64
    800032ee:	4581                	li	a1,0
    800032f0:	854e                	mv	a0,s3
    800032f2:	9b1fd0ef          	jal	80000ca2 <memset>
      dip->type = type;
    800032f6:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    800032fa:	8526                	mv	a0,s1
    800032fc:	445000ef          	jal	80003f40 <log_write>
      brelse(bp);
    80003300:	8526                	mv	a0,s1
    80003302:	b0dff0ef          	jal	80002e0e <brelse>
      return iget(dev, inum);
    80003306:	0009059b          	sext.w	a1,s2
    8000330a:	8556                	mv	a0,s5
    8000330c:	e53ff0ef          	jal	8000315e <iget>
    80003310:	74a2                	ld	s1,40(sp)
    80003312:	7902                	ld	s2,32(sp)
    80003314:	69e2                	ld	s3,24(sp)
    80003316:	6a42                	ld	s4,16(sp)
    80003318:	6aa2                	ld	s5,8(sp)
    8000331a:	6b02                	ld	s6,0(sp)
    8000331c:	b7d9                	j	800032e2 <ialloc+0x80>

000000008000331e <iupdate>:
{
    8000331e:	1101                	addi	sp,sp,-32
    80003320:	ec06                	sd	ra,24(sp)
    80003322:	e822                	sd	s0,16(sp)
    80003324:	e426                	sd	s1,8(sp)
    80003326:	e04a                	sd	s2,0(sp)
    80003328:	1000                	addi	s0,sp,32
    8000332a:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000332c:	415c                	lw	a5,4(a0)
    8000332e:	0047d79b          	srliw	a5,a5,0x4
    80003332:	0001e597          	auipc	a1,0x1e
    80003336:	f965a583          	lw	a1,-106(a1) # 800212c8 <sb+0x18>
    8000333a:	9dbd                	addw	a1,a1,a5
    8000333c:	4108                	lw	a0,0(a0)
    8000333e:	9c9ff0ef          	jal	80002d06 <bread>
    80003342:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003344:	05850793          	addi	a5,a0,88
    80003348:	40d8                	lw	a4,4(s1)
    8000334a:	8b3d                	andi	a4,a4,15
    8000334c:	071a                	slli	a4,a4,0x6
    8000334e:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003350:	04449703          	lh	a4,68(s1)
    80003354:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003358:	04649703          	lh	a4,70(s1)
    8000335c:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80003360:	04849703          	lh	a4,72(s1)
    80003364:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003368:	04a49703          	lh	a4,74(s1)
    8000336c:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80003370:	44f8                	lw	a4,76(s1)
    80003372:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003374:	03400613          	li	a2,52
    80003378:	05048593          	addi	a1,s1,80
    8000337c:	00c78513          	addi	a0,a5,12
    80003380:	97ffd0ef          	jal	80000cfe <memmove>
  log_write(bp);
    80003384:	854a                	mv	a0,s2
    80003386:	3bb000ef          	jal	80003f40 <log_write>
  brelse(bp);
    8000338a:	854a                	mv	a0,s2
    8000338c:	a83ff0ef          	jal	80002e0e <brelse>
}
    80003390:	60e2                	ld	ra,24(sp)
    80003392:	6442                	ld	s0,16(sp)
    80003394:	64a2                	ld	s1,8(sp)
    80003396:	6902                	ld	s2,0(sp)
    80003398:	6105                	addi	sp,sp,32
    8000339a:	8082                	ret

000000008000339c <idup>:
{
    8000339c:	1101                	addi	sp,sp,-32
    8000339e:	ec06                	sd	ra,24(sp)
    800033a0:	e822                	sd	s0,16(sp)
    800033a2:	e426                	sd	s1,8(sp)
    800033a4:	1000                	addi	s0,sp,32
    800033a6:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800033a8:	0001e517          	auipc	a0,0x1e
    800033ac:	f2850513          	addi	a0,a0,-216 # 800212d0 <itable>
    800033b0:	81ffd0ef          	jal	80000bce <acquire>
  ip->ref++;
    800033b4:	449c                	lw	a5,8(s1)
    800033b6:	2785                	addiw	a5,a5,1
    800033b8:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800033ba:	0001e517          	auipc	a0,0x1e
    800033be:	f1650513          	addi	a0,a0,-234 # 800212d0 <itable>
    800033c2:	8a5fd0ef          	jal	80000c66 <release>
}
    800033c6:	8526                	mv	a0,s1
    800033c8:	60e2                	ld	ra,24(sp)
    800033ca:	6442                	ld	s0,16(sp)
    800033cc:	64a2                	ld	s1,8(sp)
    800033ce:	6105                	addi	sp,sp,32
    800033d0:	8082                	ret

00000000800033d2 <ilock>:
{
    800033d2:	1101                	addi	sp,sp,-32
    800033d4:	ec06                	sd	ra,24(sp)
    800033d6:	e822                	sd	s0,16(sp)
    800033d8:	e426                	sd	s1,8(sp)
    800033da:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    800033dc:	cd19                	beqz	a0,800033fa <ilock+0x28>
    800033de:	84aa                	mv	s1,a0
    800033e0:	451c                	lw	a5,8(a0)
    800033e2:	00f05c63          	blez	a5,800033fa <ilock+0x28>
  acquiresleep(&ip->lock);
    800033e6:	0541                	addi	a0,a0,16
    800033e8:	451000ef          	jal	80004038 <acquiresleep>
  if(ip->valid == 0){
    800033ec:	40bc                	lw	a5,64(s1)
    800033ee:	cf89                	beqz	a5,80003408 <ilock+0x36>
}
    800033f0:	60e2                	ld	ra,24(sp)
    800033f2:	6442                	ld	s0,16(sp)
    800033f4:	64a2                	ld	s1,8(sp)
    800033f6:	6105                	addi	sp,sp,32
    800033f8:	8082                	ret
    800033fa:	e04a                	sd	s2,0(sp)
    panic("ilock");
    800033fc:	00004517          	auipc	a0,0x4
    80003400:	07c50513          	addi	a0,a0,124 # 80007478 <etext+0x478>
    80003404:	bdcfd0ef          	jal	800007e0 <panic>
    80003408:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000340a:	40dc                	lw	a5,4(s1)
    8000340c:	0047d79b          	srliw	a5,a5,0x4
    80003410:	0001e597          	auipc	a1,0x1e
    80003414:	eb85a583          	lw	a1,-328(a1) # 800212c8 <sb+0x18>
    80003418:	9dbd                	addw	a1,a1,a5
    8000341a:	4088                	lw	a0,0(s1)
    8000341c:	8ebff0ef          	jal	80002d06 <bread>
    80003420:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003422:	05850593          	addi	a1,a0,88
    80003426:	40dc                	lw	a5,4(s1)
    80003428:	8bbd                	andi	a5,a5,15
    8000342a:	079a                	slli	a5,a5,0x6
    8000342c:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    8000342e:	00059783          	lh	a5,0(a1)
    80003432:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003436:	00259783          	lh	a5,2(a1)
    8000343a:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    8000343e:	00459783          	lh	a5,4(a1)
    80003442:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003446:	00659783          	lh	a5,6(a1)
    8000344a:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    8000344e:	459c                	lw	a5,8(a1)
    80003450:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003452:	03400613          	li	a2,52
    80003456:	05b1                	addi	a1,a1,12
    80003458:	05048513          	addi	a0,s1,80
    8000345c:	8a3fd0ef          	jal	80000cfe <memmove>
    brelse(bp);
    80003460:	854a                	mv	a0,s2
    80003462:	9adff0ef          	jal	80002e0e <brelse>
    ip->valid = 1;
    80003466:	4785                	li	a5,1
    80003468:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    8000346a:	04449783          	lh	a5,68(s1)
    8000346e:	c399                	beqz	a5,80003474 <ilock+0xa2>
    80003470:	6902                	ld	s2,0(sp)
    80003472:	bfbd                	j	800033f0 <ilock+0x1e>
      panic("ilock: no type");
    80003474:	00004517          	auipc	a0,0x4
    80003478:	00c50513          	addi	a0,a0,12 # 80007480 <etext+0x480>
    8000347c:	b64fd0ef          	jal	800007e0 <panic>

0000000080003480 <iunlock>:
{
    80003480:	1101                	addi	sp,sp,-32
    80003482:	ec06                	sd	ra,24(sp)
    80003484:	e822                	sd	s0,16(sp)
    80003486:	e426                	sd	s1,8(sp)
    80003488:	e04a                	sd	s2,0(sp)
    8000348a:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    8000348c:	c505                	beqz	a0,800034b4 <iunlock+0x34>
    8000348e:	84aa                	mv	s1,a0
    80003490:	01050913          	addi	s2,a0,16
    80003494:	854a                	mv	a0,s2
    80003496:	421000ef          	jal	800040b6 <holdingsleep>
    8000349a:	cd09                	beqz	a0,800034b4 <iunlock+0x34>
    8000349c:	449c                	lw	a5,8(s1)
    8000349e:	00f05b63          	blez	a5,800034b4 <iunlock+0x34>
  releasesleep(&ip->lock);
    800034a2:	854a                	mv	a0,s2
    800034a4:	3db000ef          	jal	8000407e <releasesleep>
}
    800034a8:	60e2                	ld	ra,24(sp)
    800034aa:	6442                	ld	s0,16(sp)
    800034ac:	64a2                	ld	s1,8(sp)
    800034ae:	6902                	ld	s2,0(sp)
    800034b0:	6105                	addi	sp,sp,32
    800034b2:	8082                	ret
    panic("iunlock");
    800034b4:	00004517          	auipc	a0,0x4
    800034b8:	fdc50513          	addi	a0,a0,-36 # 80007490 <etext+0x490>
    800034bc:	b24fd0ef          	jal	800007e0 <panic>

00000000800034c0 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800034c0:	7179                	addi	sp,sp,-48
    800034c2:	f406                	sd	ra,40(sp)
    800034c4:	f022                	sd	s0,32(sp)
    800034c6:	ec26                	sd	s1,24(sp)
    800034c8:	e84a                	sd	s2,16(sp)
    800034ca:	e44e                	sd	s3,8(sp)
    800034cc:	1800                	addi	s0,sp,48
    800034ce:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    800034d0:	05050493          	addi	s1,a0,80
    800034d4:	08050913          	addi	s2,a0,128
    800034d8:	a021                	j	800034e0 <itrunc+0x20>
    800034da:	0491                	addi	s1,s1,4
    800034dc:	01248b63          	beq	s1,s2,800034f2 <itrunc+0x32>
    if(ip->addrs[i]){
    800034e0:	408c                	lw	a1,0(s1)
    800034e2:	dde5                	beqz	a1,800034da <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    800034e4:	0009a503          	lw	a0,0(s3)
    800034e8:	a17ff0ef          	jal	80002efe <bfree>
      ip->addrs[i] = 0;
    800034ec:	0004a023          	sw	zero,0(s1)
    800034f0:	b7ed                	j	800034da <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    800034f2:	0809a583          	lw	a1,128(s3)
    800034f6:	ed89                	bnez	a1,80003510 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    800034f8:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    800034fc:	854e                	mv	a0,s3
    800034fe:	e21ff0ef          	jal	8000331e <iupdate>
}
    80003502:	70a2                	ld	ra,40(sp)
    80003504:	7402                	ld	s0,32(sp)
    80003506:	64e2                	ld	s1,24(sp)
    80003508:	6942                	ld	s2,16(sp)
    8000350a:	69a2                	ld	s3,8(sp)
    8000350c:	6145                	addi	sp,sp,48
    8000350e:	8082                	ret
    80003510:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003512:	0009a503          	lw	a0,0(s3)
    80003516:	ff0ff0ef          	jal	80002d06 <bread>
    8000351a:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    8000351c:	05850493          	addi	s1,a0,88
    80003520:	45850913          	addi	s2,a0,1112
    80003524:	a021                	j	8000352c <itrunc+0x6c>
    80003526:	0491                	addi	s1,s1,4
    80003528:	01248963          	beq	s1,s2,8000353a <itrunc+0x7a>
      if(a[j])
    8000352c:	408c                	lw	a1,0(s1)
    8000352e:	dde5                	beqz	a1,80003526 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003530:	0009a503          	lw	a0,0(s3)
    80003534:	9cbff0ef          	jal	80002efe <bfree>
    80003538:	b7fd                	j	80003526 <itrunc+0x66>
    brelse(bp);
    8000353a:	8552                	mv	a0,s4
    8000353c:	8d3ff0ef          	jal	80002e0e <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003540:	0809a583          	lw	a1,128(s3)
    80003544:	0009a503          	lw	a0,0(s3)
    80003548:	9b7ff0ef          	jal	80002efe <bfree>
    ip->addrs[NDIRECT] = 0;
    8000354c:	0809a023          	sw	zero,128(s3)
    80003550:	6a02                	ld	s4,0(sp)
    80003552:	b75d                	j	800034f8 <itrunc+0x38>

0000000080003554 <iput>:
{
    80003554:	1101                	addi	sp,sp,-32
    80003556:	ec06                	sd	ra,24(sp)
    80003558:	e822                	sd	s0,16(sp)
    8000355a:	e426                	sd	s1,8(sp)
    8000355c:	1000                	addi	s0,sp,32
    8000355e:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003560:	0001e517          	auipc	a0,0x1e
    80003564:	d7050513          	addi	a0,a0,-656 # 800212d0 <itable>
    80003568:	e66fd0ef          	jal	80000bce <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    8000356c:	4498                	lw	a4,8(s1)
    8000356e:	4785                	li	a5,1
    80003570:	02f70063          	beq	a4,a5,80003590 <iput+0x3c>
  ip->ref--;
    80003574:	449c                	lw	a5,8(s1)
    80003576:	37fd                	addiw	a5,a5,-1
    80003578:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000357a:	0001e517          	auipc	a0,0x1e
    8000357e:	d5650513          	addi	a0,a0,-682 # 800212d0 <itable>
    80003582:	ee4fd0ef          	jal	80000c66 <release>
}
    80003586:	60e2                	ld	ra,24(sp)
    80003588:	6442                	ld	s0,16(sp)
    8000358a:	64a2                	ld	s1,8(sp)
    8000358c:	6105                	addi	sp,sp,32
    8000358e:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003590:	40bc                	lw	a5,64(s1)
    80003592:	d3ed                	beqz	a5,80003574 <iput+0x20>
    80003594:	04a49783          	lh	a5,74(s1)
    80003598:	fff1                	bnez	a5,80003574 <iput+0x20>
    8000359a:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    8000359c:	01048913          	addi	s2,s1,16
    800035a0:	854a                	mv	a0,s2
    800035a2:	297000ef          	jal	80004038 <acquiresleep>
    release(&itable.lock);
    800035a6:	0001e517          	auipc	a0,0x1e
    800035aa:	d2a50513          	addi	a0,a0,-726 # 800212d0 <itable>
    800035ae:	eb8fd0ef          	jal	80000c66 <release>
    itrunc(ip);
    800035b2:	8526                	mv	a0,s1
    800035b4:	f0dff0ef          	jal	800034c0 <itrunc>
    ip->type = 0;
    800035b8:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    800035bc:	8526                	mv	a0,s1
    800035be:	d61ff0ef          	jal	8000331e <iupdate>
    ip->valid = 0;
    800035c2:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800035c6:	854a                	mv	a0,s2
    800035c8:	2b7000ef          	jal	8000407e <releasesleep>
    acquire(&itable.lock);
    800035cc:	0001e517          	auipc	a0,0x1e
    800035d0:	d0450513          	addi	a0,a0,-764 # 800212d0 <itable>
    800035d4:	dfafd0ef          	jal	80000bce <acquire>
    800035d8:	6902                	ld	s2,0(sp)
    800035da:	bf69                	j	80003574 <iput+0x20>

00000000800035dc <iunlockput>:
{
    800035dc:	1101                	addi	sp,sp,-32
    800035de:	ec06                	sd	ra,24(sp)
    800035e0:	e822                	sd	s0,16(sp)
    800035e2:	e426                	sd	s1,8(sp)
    800035e4:	1000                	addi	s0,sp,32
    800035e6:	84aa                	mv	s1,a0
  iunlock(ip);
    800035e8:	e99ff0ef          	jal	80003480 <iunlock>
  iput(ip);
    800035ec:	8526                	mv	a0,s1
    800035ee:	f67ff0ef          	jal	80003554 <iput>
}
    800035f2:	60e2                	ld	ra,24(sp)
    800035f4:	6442                	ld	s0,16(sp)
    800035f6:	64a2                	ld	s1,8(sp)
    800035f8:	6105                	addi	sp,sp,32
    800035fa:	8082                	ret

00000000800035fc <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800035fc:	0001e717          	auipc	a4,0x1e
    80003600:	cc072703          	lw	a4,-832(a4) # 800212bc <sb+0xc>
    80003604:	4785                	li	a5,1
    80003606:	0ae7ff63          	bgeu	a5,a4,800036c4 <ireclaim+0xc8>
{
    8000360a:	7139                	addi	sp,sp,-64
    8000360c:	fc06                	sd	ra,56(sp)
    8000360e:	f822                	sd	s0,48(sp)
    80003610:	f426                	sd	s1,40(sp)
    80003612:	f04a                	sd	s2,32(sp)
    80003614:	ec4e                	sd	s3,24(sp)
    80003616:	e852                	sd	s4,16(sp)
    80003618:	e456                	sd	s5,8(sp)
    8000361a:	e05a                	sd	s6,0(sp)
    8000361c:	0080                	addi	s0,sp,64
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000361e:	4485                	li	s1,1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003620:	00050a1b          	sext.w	s4,a0
    80003624:	0001ea97          	auipc	s5,0x1e
    80003628:	c8ca8a93          	addi	s5,s5,-884 # 800212b0 <sb>
      printf("ireclaim: orphaned inode %d\n", inum);
    8000362c:	00004b17          	auipc	s6,0x4
    80003630:	e6cb0b13          	addi	s6,s6,-404 # 80007498 <etext+0x498>
    80003634:	a099                	j	8000367a <ireclaim+0x7e>
    80003636:	85ce                	mv	a1,s3
    80003638:	855a                	mv	a0,s6
    8000363a:	ec1fc0ef          	jal	800004fa <printf>
      ip = iget(dev, inum);
    8000363e:	85ce                	mv	a1,s3
    80003640:	8552                	mv	a0,s4
    80003642:	b1dff0ef          	jal	8000315e <iget>
    80003646:	89aa                	mv	s3,a0
    brelse(bp);
    80003648:	854a                	mv	a0,s2
    8000364a:	fc4ff0ef          	jal	80002e0e <brelse>
    if (ip) {
    8000364e:	00098f63          	beqz	s3,8000366c <ireclaim+0x70>
      begin_op();
    80003652:	76a000ef          	jal	80003dbc <begin_op>
      ilock(ip);
    80003656:	854e                	mv	a0,s3
    80003658:	d7bff0ef          	jal	800033d2 <ilock>
      iunlock(ip);
    8000365c:	854e                	mv	a0,s3
    8000365e:	e23ff0ef          	jal	80003480 <iunlock>
      iput(ip);
    80003662:	854e                	mv	a0,s3
    80003664:	ef1ff0ef          	jal	80003554 <iput>
      end_op();
    80003668:	7be000ef          	jal	80003e26 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000366c:	0485                	addi	s1,s1,1
    8000366e:	00caa703          	lw	a4,12(s5)
    80003672:	0004879b          	sext.w	a5,s1
    80003676:	02e7fd63          	bgeu	a5,a4,800036b0 <ireclaim+0xb4>
    8000367a:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000367e:	0044d593          	srli	a1,s1,0x4
    80003682:	018aa783          	lw	a5,24(s5)
    80003686:	9dbd                	addw	a1,a1,a5
    80003688:	8552                	mv	a0,s4
    8000368a:	e7cff0ef          	jal	80002d06 <bread>
    8000368e:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003690:	05850793          	addi	a5,a0,88
    80003694:	00f9f713          	andi	a4,s3,15
    80003698:	071a                	slli	a4,a4,0x6
    8000369a:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) {  // is an orphaned inode
    8000369c:	00079703          	lh	a4,0(a5)
    800036a0:	c701                	beqz	a4,800036a8 <ireclaim+0xac>
    800036a2:	00679783          	lh	a5,6(a5)
    800036a6:	dbc1                	beqz	a5,80003636 <ireclaim+0x3a>
    brelse(bp);
    800036a8:	854a                	mv	a0,s2
    800036aa:	f64ff0ef          	jal	80002e0e <brelse>
    if (ip) {
    800036ae:	bf7d                	j	8000366c <ireclaim+0x70>
}
    800036b0:	70e2                	ld	ra,56(sp)
    800036b2:	7442                	ld	s0,48(sp)
    800036b4:	74a2                	ld	s1,40(sp)
    800036b6:	7902                	ld	s2,32(sp)
    800036b8:	69e2                	ld	s3,24(sp)
    800036ba:	6a42                	ld	s4,16(sp)
    800036bc:	6aa2                	ld	s5,8(sp)
    800036be:	6b02                	ld	s6,0(sp)
    800036c0:	6121                	addi	sp,sp,64
    800036c2:	8082                	ret
    800036c4:	8082                	ret

00000000800036c6 <fsinit>:
fsinit(int dev) {
    800036c6:	7179                	addi	sp,sp,-48
    800036c8:	f406                	sd	ra,40(sp)
    800036ca:	f022                	sd	s0,32(sp)
    800036cc:	ec26                	sd	s1,24(sp)
    800036ce:	e84a                	sd	s2,16(sp)
    800036d0:	e44e                	sd	s3,8(sp)
    800036d2:	1800                	addi	s0,sp,48
    800036d4:	84aa                	mv	s1,a0
  bp = bread(dev, 1);
    800036d6:	4585                	li	a1,1
    800036d8:	e2eff0ef          	jal	80002d06 <bread>
    800036dc:	892a                	mv	s2,a0
  memmove(sb, bp->data, sizeof(*sb));
    800036de:	0001e997          	auipc	s3,0x1e
    800036e2:	bd298993          	addi	s3,s3,-1070 # 800212b0 <sb>
    800036e6:	02000613          	li	a2,32
    800036ea:	05850593          	addi	a1,a0,88
    800036ee:	854e                	mv	a0,s3
    800036f0:	e0efd0ef          	jal	80000cfe <memmove>
  brelse(bp);
    800036f4:	854a                	mv	a0,s2
    800036f6:	f18ff0ef          	jal	80002e0e <brelse>
  if(sb.magic != FSMAGIC)
    800036fa:	0009a703          	lw	a4,0(s3)
    800036fe:	102037b7          	lui	a5,0x10203
    80003702:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003706:	02f71363          	bne	a4,a5,8000372c <fsinit+0x66>
  initlog(dev, &sb);
    8000370a:	0001e597          	auipc	a1,0x1e
    8000370e:	ba658593          	addi	a1,a1,-1114 # 800212b0 <sb>
    80003712:	8526                	mv	a0,s1
    80003714:	62a000ef          	jal	80003d3e <initlog>
  ireclaim(dev);
    80003718:	8526                	mv	a0,s1
    8000371a:	ee3ff0ef          	jal	800035fc <ireclaim>
}
    8000371e:	70a2                	ld	ra,40(sp)
    80003720:	7402                	ld	s0,32(sp)
    80003722:	64e2                	ld	s1,24(sp)
    80003724:	6942                	ld	s2,16(sp)
    80003726:	69a2                	ld	s3,8(sp)
    80003728:	6145                	addi	sp,sp,48
    8000372a:	8082                	ret
    panic("invalid file system");
    8000372c:	00004517          	auipc	a0,0x4
    80003730:	d8c50513          	addi	a0,a0,-628 # 800074b8 <etext+0x4b8>
    80003734:	8acfd0ef          	jal	800007e0 <panic>

0000000080003738 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003738:	1141                	addi	sp,sp,-16
    8000373a:	e422                	sd	s0,8(sp)
    8000373c:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    8000373e:	411c                	lw	a5,0(a0)
    80003740:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003742:	415c                	lw	a5,4(a0)
    80003744:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003746:	04451783          	lh	a5,68(a0)
    8000374a:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    8000374e:	04a51783          	lh	a5,74(a0)
    80003752:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003756:	04c56783          	lwu	a5,76(a0)
    8000375a:	e99c                	sd	a5,16(a1)
}
    8000375c:	6422                	ld	s0,8(sp)
    8000375e:	0141                	addi	sp,sp,16
    80003760:	8082                	ret

0000000080003762 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003762:	457c                	lw	a5,76(a0)
    80003764:	0ed7eb63          	bltu	a5,a3,8000385a <readi+0xf8>
{
    80003768:	7159                	addi	sp,sp,-112
    8000376a:	f486                	sd	ra,104(sp)
    8000376c:	f0a2                	sd	s0,96(sp)
    8000376e:	eca6                	sd	s1,88(sp)
    80003770:	e0d2                	sd	s4,64(sp)
    80003772:	fc56                	sd	s5,56(sp)
    80003774:	f85a                	sd	s6,48(sp)
    80003776:	f45e                	sd	s7,40(sp)
    80003778:	1880                	addi	s0,sp,112
    8000377a:	8b2a                	mv	s6,a0
    8000377c:	8bae                	mv	s7,a1
    8000377e:	8a32                	mv	s4,a2
    80003780:	84b6                	mv	s1,a3
    80003782:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    80003784:	9f35                	addw	a4,a4,a3
    return 0;
    80003786:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80003788:	0cd76063          	bltu	a4,a3,80003848 <readi+0xe6>
    8000378c:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    8000378e:	00e7f463          	bgeu	a5,a4,80003796 <readi+0x34>
    n = ip->size - off;
    80003792:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003796:	080a8f63          	beqz	s5,80003834 <readi+0xd2>
    8000379a:	e8ca                	sd	s2,80(sp)
    8000379c:	f062                	sd	s8,32(sp)
    8000379e:	ec66                	sd	s9,24(sp)
    800037a0:	e86a                	sd	s10,16(sp)
    800037a2:	e46e                	sd	s11,8(sp)
    800037a4:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800037a6:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    800037aa:	5c7d                	li	s8,-1
    800037ac:	a80d                	j	800037de <readi+0x7c>
    800037ae:	020d1d93          	slli	s11,s10,0x20
    800037b2:	020ddd93          	srli	s11,s11,0x20
    800037b6:	05890613          	addi	a2,s2,88
    800037ba:	86ee                	mv	a3,s11
    800037bc:	963a                	add	a2,a2,a4
    800037be:	85d2                	mv	a1,s4
    800037c0:	855e                	mv	a0,s7
    800037c2:	bd5fe0ef          	jal	80002396 <either_copyout>
    800037c6:	05850763          	beq	a0,s8,80003814 <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    800037ca:	854a                	mv	a0,s2
    800037cc:	e42ff0ef          	jal	80002e0e <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800037d0:	013d09bb          	addw	s3,s10,s3
    800037d4:	009d04bb          	addw	s1,s10,s1
    800037d8:	9a6e                	add	s4,s4,s11
    800037da:	0559f763          	bgeu	s3,s5,80003828 <readi+0xc6>
    uint addr = bmap(ip, off/BSIZE);
    800037de:	00a4d59b          	srliw	a1,s1,0xa
    800037e2:	855a                	mv	a0,s6
    800037e4:	8a7ff0ef          	jal	8000308a <bmap>
    800037e8:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    800037ec:	c5b1                	beqz	a1,80003838 <readi+0xd6>
    bp = bread(ip->dev, addr);
    800037ee:	000b2503          	lw	a0,0(s6)
    800037f2:	d14ff0ef          	jal	80002d06 <bread>
    800037f6:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800037f8:	3ff4f713          	andi	a4,s1,1023
    800037fc:	40ec87bb          	subw	a5,s9,a4
    80003800:	413a86bb          	subw	a3,s5,s3
    80003804:	8d3e                	mv	s10,a5
    80003806:	2781                	sext.w	a5,a5
    80003808:	0006861b          	sext.w	a2,a3
    8000380c:	faf671e3          	bgeu	a2,a5,800037ae <readi+0x4c>
    80003810:	8d36                	mv	s10,a3
    80003812:	bf71                	j	800037ae <readi+0x4c>
      brelse(bp);
    80003814:	854a                	mv	a0,s2
    80003816:	df8ff0ef          	jal	80002e0e <brelse>
      tot = -1;
    8000381a:	59fd                	li	s3,-1
      break;
    8000381c:	6946                	ld	s2,80(sp)
    8000381e:	7c02                	ld	s8,32(sp)
    80003820:	6ce2                	ld	s9,24(sp)
    80003822:	6d42                	ld	s10,16(sp)
    80003824:	6da2                	ld	s11,8(sp)
    80003826:	a831                	j	80003842 <readi+0xe0>
    80003828:	6946                	ld	s2,80(sp)
    8000382a:	7c02                	ld	s8,32(sp)
    8000382c:	6ce2                	ld	s9,24(sp)
    8000382e:	6d42                	ld	s10,16(sp)
    80003830:	6da2                	ld	s11,8(sp)
    80003832:	a801                	j	80003842 <readi+0xe0>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003834:	89d6                	mv	s3,s5
    80003836:	a031                	j	80003842 <readi+0xe0>
    80003838:	6946                	ld	s2,80(sp)
    8000383a:	7c02                	ld	s8,32(sp)
    8000383c:	6ce2                	ld	s9,24(sp)
    8000383e:	6d42                	ld	s10,16(sp)
    80003840:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003842:	0009851b          	sext.w	a0,s3
    80003846:	69a6                	ld	s3,72(sp)
}
    80003848:	70a6                	ld	ra,104(sp)
    8000384a:	7406                	ld	s0,96(sp)
    8000384c:	64e6                	ld	s1,88(sp)
    8000384e:	6a06                	ld	s4,64(sp)
    80003850:	7ae2                	ld	s5,56(sp)
    80003852:	7b42                	ld	s6,48(sp)
    80003854:	7ba2                	ld	s7,40(sp)
    80003856:	6165                	addi	sp,sp,112
    80003858:	8082                	ret
    return 0;
    8000385a:	4501                	li	a0,0
}
    8000385c:	8082                	ret

000000008000385e <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    8000385e:	457c                	lw	a5,76(a0)
    80003860:	10d7e063          	bltu	a5,a3,80003960 <writei+0x102>
{
    80003864:	7159                	addi	sp,sp,-112
    80003866:	f486                	sd	ra,104(sp)
    80003868:	f0a2                	sd	s0,96(sp)
    8000386a:	e8ca                	sd	s2,80(sp)
    8000386c:	e0d2                	sd	s4,64(sp)
    8000386e:	fc56                	sd	s5,56(sp)
    80003870:	f85a                	sd	s6,48(sp)
    80003872:	f45e                	sd	s7,40(sp)
    80003874:	1880                	addi	s0,sp,112
    80003876:	8aaa                	mv	s5,a0
    80003878:	8bae                	mv	s7,a1
    8000387a:	8a32                	mv	s4,a2
    8000387c:	8936                	mv	s2,a3
    8000387e:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003880:	00e687bb          	addw	a5,a3,a4
    80003884:	0ed7e063          	bltu	a5,a3,80003964 <writei+0x106>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80003888:	00043737          	lui	a4,0x43
    8000388c:	0cf76e63          	bltu	a4,a5,80003968 <writei+0x10a>
    80003890:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003892:	0a0b0f63          	beqz	s6,80003950 <writei+0xf2>
    80003896:	eca6                	sd	s1,88(sp)
    80003898:	f062                	sd	s8,32(sp)
    8000389a:	ec66                	sd	s9,24(sp)
    8000389c:	e86a                	sd	s10,16(sp)
    8000389e:	e46e                	sd	s11,8(sp)
    800038a0:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800038a2:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    800038a6:	5c7d                	li	s8,-1
    800038a8:	a825                	j	800038e0 <writei+0x82>
    800038aa:	020d1d93          	slli	s11,s10,0x20
    800038ae:	020ddd93          	srli	s11,s11,0x20
    800038b2:	05848513          	addi	a0,s1,88
    800038b6:	86ee                	mv	a3,s11
    800038b8:	8652                	mv	a2,s4
    800038ba:	85de                	mv	a1,s7
    800038bc:	953a                	add	a0,a0,a4
    800038be:	b23fe0ef          	jal	800023e0 <either_copyin>
    800038c2:	05850a63          	beq	a0,s8,80003916 <writei+0xb8>
      brelse(bp);
      break;
    }
    log_write(bp);
    800038c6:	8526                	mv	a0,s1
    800038c8:	678000ef          	jal	80003f40 <log_write>
    brelse(bp);
    800038cc:	8526                	mv	a0,s1
    800038ce:	d40ff0ef          	jal	80002e0e <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800038d2:	013d09bb          	addw	s3,s10,s3
    800038d6:	012d093b          	addw	s2,s10,s2
    800038da:	9a6e                	add	s4,s4,s11
    800038dc:	0569f063          	bgeu	s3,s6,8000391c <writei+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    800038e0:	00a9559b          	srliw	a1,s2,0xa
    800038e4:	8556                	mv	a0,s5
    800038e6:	fa4ff0ef          	jal	8000308a <bmap>
    800038ea:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    800038ee:	c59d                	beqz	a1,8000391c <writei+0xbe>
    bp = bread(ip->dev, addr);
    800038f0:	000aa503          	lw	a0,0(s5)
    800038f4:	c12ff0ef          	jal	80002d06 <bread>
    800038f8:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800038fa:	3ff97713          	andi	a4,s2,1023
    800038fe:	40ec87bb          	subw	a5,s9,a4
    80003902:	413b06bb          	subw	a3,s6,s3
    80003906:	8d3e                	mv	s10,a5
    80003908:	2781                	sext.w	a5,a5
    8000390a:	0006861b          	sext.w	a2,a3
    8000390e:	f8f67ee3          	bgeu	a2,a5,800038aa <writei+0x4c>
    80003912:	8d36                	mv	s10,a3
    80003914:	bf59                	j	800038aa <writei+0x4c>
      brelse(bp);
    80003916:	8526                	mv	a0,s1
    80003918:	cf6ff0ef          	jal	80002e0e <brelse>
  }

  if(off > ip->size)
    8000391c:	04caa783          	lw	a5,76(s5)
    80003920:	0327fa63          	bgeu	a5,s2,80003954 <writei+0xf6>
    ip->size = off;
    80003924:	052aa623          	sw	s2,76(s5)
    80003928:	64e6                	ld	s1,88(sp)
    8000392a:	7c02                	ld	s8,32(sp)
    8000392c:	6ce2                	ld	s9,24(sp)
    8000392e:	6d42                	ld	s10,16(sp)
    80003930:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003932:	8556                	mv	a0,s5
    80003934:	9ebff0ef          	jal	8000331e <iupdate>

  return tot;
    80003938:	0009851b          	sext.w	a0,s3
    8000393c:	69a6                	ld	s3,72(sp)
}
    8000393e:	70a6                	ld	ra,104(sp)
    80003940:	7406                	ld	s0,96(sp)
    80003942:	6946                	ld	s2,80(sp)
    80003944:	6a06                	ld	s4,64(sp)
    80003946:	7ae2                	ld	s5,56(sp)
    80003948:	7b42                	ld	s6,48(sp)
    8000394a:	7ba2                	ld	s7,40(sp)
    8000394c:	6165                	addi	sp,sp,112
    8000394e:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003950:	89da                	mv	s3,s6
    80003952:	b7c5                	j	80003932 <writei+0xd4>
    80003954:	64e6                	ld	s1,88(sp)
    80003956:	7c02                	ld	s8,32(sp)
    80003958:	6ce2                	ld	s9,24(sp)
    8000395a:	6d42                	ld	s10,16(sp)
    8000395c:	6da2                	ld	s11,8(sp)
    8000395e:	bfd1                	j	80003932 <writei+0xd4>
    return -1;
    80003960:	557d                	li	a0,-1
}
    80003962:	8082                	ret
    return -1;
    80003964:	557d                	li	a0,-1
    80003966:	bfe1                	j	8000393e <writei+0xe0>
    return -1;
    80003968:	557d                	li	a0,-1
    8000396a:	bfd1                	j	8000393e <writei+0xe0>

000000008000396c <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    8000396c:	1141                	addi	sp,sp,-16
    8000396e:	e406                	sd	ra,8(sp)
    80003970:	e022                	sd	s0,0(sp)
    80003972:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003974:	4639                	li	a2,14
    80003976:	bf8fd0ef          	jal	80000d6e <strncmp>
}
    8000397a:	60a2                	ld	ra,8(sp)
    8000397c:	6402                	ld	s0,0(sp)
    8000397e:	0141                	addi	sp,sp,16
    80003980:	8082                	ret

0000000080003982 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003982:	7139                	addi	sp,sp,-64
    80003984:	fc06                	sd	ra,56(sp)
    80003986:	f822                	sd	s0,48(sp)
    80003988:	f426                	sd	s1,40(sp)
    8000398a:	f04a                	sd	s2,32(sp)
    8000398c:	ec4e                	sd	s3,24(sp)
    8000398e:	e852                	sd	s4,16(sp)
    80003990:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80003992:	04451703          	lh	a4,68(a0)
    80003996:	4785                	li	a5,1
    80003998:	00f71a63          	bne	a4,a5,800039ac <dirlookup+0x2a>
    8000399c:	892a                	mv	s2,a0
    8000399e:	89ae                	mv	s3,a1
    800039a0:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    800039a2:	457c                	lw	a5,76(a0)
    800039a4:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    800039a6:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    800039a8:	e39d                	bnez	a5,800039ce <dirlookup+0x4c>
    800039aa:	a095                	j	80003a0e <dirlookup+0x8c>
    panic("dirlookup not DIR");
    800039ac:	00004517          	auipc	a0,0x4
    800039b0:	b2450513          	addi	a0,a0,-1244 # 800074d0 <etext+0x4d0>
    800039b4:	e2dfc0ef          	jal	800007e0 <panic>
      panic("dirlookup read");
    800039b8:	00004517          	auipc	a0,0x4
    800039bc:	b3050513          	addi	a0,a0,-1232 # 800074e8 <etext+0x4e8>
    800039c0:	e21fc0ef          	jal	800007e0 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    800039c4:	24c1                	addiw	s1,s1,16
    800039c6:	04c92783          	lw	a5,76(s2)
    800039ca:	04f4f163          	bgeu	s1,a5,80003a0c <dirlookup+0x8a>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800039ce:	4741                	li	a4,16
    800039d0:	86a6                	mv	a3,s1
    800039d2:	fc040613          	addi	a2,s0,-64
    800039d6:	4581                	li	a1,0
    800039d8:	854a                	mv	a0,s2
    800039da:	d89ff0ef          	jal	80003762 <readi>
    800039de:	47c1                	li	a5,16
    800039e0:	fcf51ce3          	bne	a0,a5,800039b8 <dirlookup+0x36>
    if(de.inum == 0)
    800039e4:	fc045783          	lhu	a5,-64(s0)
    800039e8:	dff1                	beqz	a5,800039c4 <dirlookup+0x42>
    if(namecmp(name, de.name) == 0){
    800039ea:	fc240593          	addi	a1,s0,-62
    800039ee:	854e                	mv	a0,s3
    800039f0:	f7dff0ef          	jal	8000396c <namecmp>
    800039f4:	f961                	bnez	a0,800039c4 <dirlookup+0x42>
      if(poff)
    800039f6:	000a0463          	beqz	s4,800039fe <dirlookup+0x7c>
        *poff = off;
    800039fa:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    800039fe:	fc045583          	lhu	a1,-64(s0)
    80003a02:	00092503          	lw	a0,0(s2)
    80003a06:	f58ff0ef          	jal	8000315e <iget>
    80003a0a:	a011                	j	80003a0e <dirlookup+0x8c>
  return 0;
    80003a0c:	4501                	li	a0,0
}
    80003a0e:	70e2                	ld	ra,56(sp)
    80003a10:	7442                	ld	s0,48(sp)
    80003a12:	74a2                	ld	s1,40(sp)
    80003a14:	7902                	ld	s2,32(sp)
    80003a16:	69e2                	ld	s3,24(sp)
    80003a18:	6a42                	ld	s4,16(sp)
    80003a1a:	6121                	addi	sp,sp,64
    80003a1c:	8082                	ret

0000000080003a1e <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80003a1e:	711d                	addi	sp,sp,-96
    80003a20:	ec86                	sd	ra,88(sp)
    80003a22:	e8a2                	sd	s0,80(sp)
    80003a24:	e4a6                	sd	s1,72(sp)
    80003a26:	e0ca                	sd	s2,64(sp)
    80003a28:	fc4e                	sd	s3,56(sp)
    80003a2a:	f852                	sd	s4,48(sp)
    80003a2c:	f456                	sd	s5,40(sp)
    80003a2e:	f05a                	sd	s6,32(sp)
    80003a30:	ec5e                	sd	s7,24(sp)
    80003a32:	e862                	sd	s8,16(sp)
    80003a34:	e466                	sd	s9,8(sp)
    80003a36:	1080                	addi	s0,sp,96
    80003a38:	84aa                	mv	s1,a0
    80003a3a:	8b2e                	mv	s6,a1
    80003a3c:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003a3e:	00054703          	lbu	a4,0(a0)
    80003a42:	02f00793          	li	a5,47
    80003a46:	00f70e63          	beq	a4,a5,80003a62 <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003a4a:	e85fd0ef          	jal	800018ce <myproc>
    80003a4e:	15053503          	ld	a0,336(a0)
    80003a52:	94bff0ef          	jal	8000339c <idup>
    80003a56:	8a2a                	mv	s4,a0
  while(*path == '/')
    80003a58:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    80003a5c:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003a5e:	4b85                	li	s7,1
    80003a60:	a871                	j	80003afc <namex+0xde>
    ip = iget(ROOTDEV, ROOTINO);
    80003a62:	4585                	li	a1,1
    80003a64:	4505                	li	a0,1
    80003a66:	ef8ff0ef          	jal	8000315e <iget>
    80003a6a:	8a2a                	mv	s4,a0
    80003a6c:	b7f5                	j	80003a58 <namex+0x3a>
      iunlockput(ip);
    80003a6e:	8552                	mv	a0,s4
    80003a70:	b6dff0ef          	jal	800035dc <iunlockput>
      return 0;
    80003a74:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003a76:	8552                	mv	a0,s4
    80003a78:	60e6                	ld	ra,88(sp)
    80003a7a:	6446                	ld	s0,80(sp)
    80003a7c:	64a6                	ld	s1,72(sp)
    80003a7e:	6906                	ld	s2,64(sp)
    80003a80:	79e2                	ld	s3,56(sp)
    80003a82:	7a42                	ld	s4,48(sp)
    80003a84:	7aa2                	ld	s5,40(sp)
    80003a86:	7b02                	ld	s6,32(sp)
    80003a88:	6be2                	ld	s7,24(sp)
    80003a8a:	6c42                	ld	s8,16(sp)
    80003a8c:	6ca2                	ld	s9,8(sp)
    80003a8e:	6125                	addi	sp,sp,96
    80003a90:	8082                	ret
      iunlock(ip);
    80003a92:	8552                	mv	a0,s4
    80003a94:	9edff0ef          	jal	80003480 <iunlock>
      return ip;
    80003a98:	bff9                	j	80003a76 <namex+0x58>
      iunlockput(ip);
    80003a9a:	8552                	mv	a0,s4
    80003a9c:	b41ff0ef          	jal	800035dc <iunlockput>
      return 0;
    80003aa0:	8a4e                	mv	s4,s3
    80003aa2:	bfd1                	j	80003a76 <namex+0x58>
  len = path - s;
    80003aa4:	40998633          	sub	a2,s3,s1
    80003aa8:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    80003aac:	099c5063          	bge	s8,s9,80003b2c <namex+0x10e>
    memmove(name, s, DIRSIZ);
    80003ab0:	4639                	li	a2,14
    80003ab2:	85a6                	mv	a1,s1
    80003ab4:	8556                	mv	a0,s5
    80003ab6:	a48fd0ef          	jal	80000cfe <memmove>
    80003aba:	84ce                	mv	s1,s3
  while(*path == '/')
    80003abc:	0004c783          	lbu	a5,0(s1)
    80003ac0:	01279763          	bne	a5,s2,80003ace <namex+0xb0>
    path++;
    80003ac4:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003ac6:	0004c783          	lbu	a5,0(s1)
    80003aca:	ff278de3          	beq	a5,s2,80003ac4 <namex+0xa6>
    ilock(ip);
    80003ace:	8552                	mv	a0,s4
    80003ad0:	903ff0ef          	jal	800033d2 <ilock>
    if(ip->type != T_DIR){
    80003ad4:	044a1783          	lh	a5,68(s4)
    80003ad8:	f9779be3          	bne	a5,s7,80003a6e <namex+0x50>
    if(nameiparent && *path == '\0'){
    80003adc:	000b0563          	beqz	s6,80003ae6 <namex+0xc8>
    80003ae0:	0004c783          	lbu	a5,0(s1)
    80003ae4:	d7dd                	beqz	a5,80003a92 <namex+0x74>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003ae6:	4601                	li	a2,0
    80003ae8:	85d6                	mv	a1,s5
    80003aea:	8552                	mv	a0,s4
    80003aec:	e97ff0ef          	jal	80003982 <dirlookup>
    80003af0:	89aa                	mv	s3,a0
    80003af2:	d545                	beqz	a0,80003a9a <namex+0x7c>
    iunlockput(ip);
    80003af4:	8552                	mv	a0,s4
    80003af6:	ae7ff0ef          	jal	800035dc <iunlockput>
    ip = next;
    80003afa:	8a4e                	mv	s4,s3
  while(*path == '/')
    80003afc:	0004c783          	lbu	a5,0(s1)
    80003b00:	01279763          	bne	a5,s2,80003b0e <namex+0xf0>
    path++;
    80003b04:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003b06:	0004c783          	lbu	a5,0(s1)
    80003b0a:	ff278de3          	beq	a5,s2,80003b04 <namex+0xe6>
  if(*path == 0)
    80003b0e:	cb8d                	beqz	a5,80003b40 <namex+0x122>
  while(*path != '/' && *path != 0)
    80003b10:	0004c783          	lbu	a5,0(s1)
    80003b14:	89a6                	mv	s3,s1
  len = path - s;
    80003b16:	4c81                	li	s9,0
    80003b18:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    80003b1a:	01278963          	beq	a5,s2,80003b2c <namex+0x10e>
    80003b1e:	d3d9                	beqz	a5,80003aa4 <namex+0x86>
    path++;
    80003b20:	0985                	addi	s3,s3,1
  while(*path != '/' && *path != 0)
    80003b22:	0009c783          	lbu	a5,0(s3)
    80003b26:	ff279ce3          	bne	a5,s2,80003b1e <namex+0x100>
    80003b2a:	bfad                	j	80003aa4 <namex+0x86>
    memmove(name, s, len);
    80003b2c:	2601                	sext.w	a2,a2
    80003b2e:	85a6                	mv	a1,s1
    80003b30:	8556                	mv	a0,s5
    80003b32:	9ccfd0ef          	jal	80000cfe <memmove>
    name[len] = 0;
    80003b36:	9cd6                	add	s9,s9,s5
    80003b38:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80003b3c:	84ce                	mv	s1,s3
    80003b3e:	bfbd                	j	80003abc <namex+0x9e>
  if(nameiparent){
    80003b40:	f20b0be3          	beqz	s6,80003a76 <namex+0x58>
    iput(ip);
    80003b44:	8552                	mv	a0,s4
    80003b46:	a0fff0ef          	jal	80003554 <iput>
    return 0;
    80003b4a:	4a01                	li	s4,0
    80003b4c:	b72d                	j	80003a76 <namex+0x58>

0000000080003b4e <dirlink>:
{
    80003b4e:	7139                	addi	sp,sp,-64
    80003b50:	fc06                	sd	ra,56(sp)
    80003b52:	f822                	sd	s0,48(sp)
    80003b54:	f04a                	sd	s2,32(sp)
    80003b56:	ec4e                	sd	s3,24(sp)
    80003b58:	e852                	sd	s4,16(sp)
    80003b5a:	0080                	addi	s0,sp,64
    80003b5c:	892a                	mv	s2,a0
    80003b5e:	8a2e                	mv	s4,a1
    80003b60:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003b62:	4601                	li	a2,0
    80003b64:	e1fff0ef          	jal	80003982 <dirlookup>
    80003b68:	e535                	bnez	a0,80003bd4 <dirlink+0x86>
    80003b6a:	f426                	sd	s1,40(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003b6c:	04c92483          	lw	s1,76(s2)
    80003b70:	c48d                	beqz	s1,80003b9a <dirlink+0x4c>
    80003b72:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003b74:	4741                	li	a4,16
    80003b76:	86a6                	mv	a3,s1
    80003b78:	fc040613          	addi	a2,s0,-64
    80003b7c:	4581                	li	a1,0
    80003b7e:	854a                	mv	a0,s2
    80003b80:	be3ff0ef          	jal	80003762 <readi>
    80003b84:	47c1                	li	a5,16
    80003b86:	04f51b63          	bne	a0,a5,80003bdc <dirlink+0x8e>
    if(de.inum == 0)
    80003b8a:	fc045783          	lhu	a5,-64(s0)
    80003b8e:	c791                	beqz	a5,80003b9a <dirlink+0x4c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003b90:	24c1                	addiw	s1,s1,16
    80003b92:	04c92783          	lw	a5,76(s2)
    80003b96:	fcf4efe3          	bltu	s1,a5,80003b74 <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    80003b9a:	4639                	li	a2,14
    80003b9c:	85d2                	mv	a1,s4
    80003b9e:	fc240513          	addi	a0,s0,-62
    80003ba2:	a02fd0ef          	jal	80000da4 <strncpy>
  de.inum = inum;
    80003ba6:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003baa:	4741                	li	a4,16
    80003bac:	86a6                	mv	a3,s1
    80003bae:	fc040613          	addi	a2,s0,-64
    80003bb2:	4581                	li	a1,0
    80003bb4:	854a                	mv	a0,s2
    80003bb6:	ca9ff0ef          	jal	8000385e <writei>
    80003bba:	1541                	addi	a0,a0,-16
    80003bbc:	00a03533          	snez	a0,a0
    80003bc0:	40a00533          	neg	a0,a0
    80003bc4:	74a2                	ld	s1,40(sp)
}
    80003bc6:	70e2                	ld	ra,56(sp)
    80003bc8:	7442                	ld	s0,48(sp)
    80003bca:	7902                	ld	s2,32(sp)
    80003bcc:	69e2                	ld	s3,24(sp)
    80003bce:	6a42                	ld	s4,16(sp)
    80003bd0:	6121                	addi	sp,sp,64
    80003bd2:	8082                	ret
    iput(ip);
    80003bd4:	981ff0ef          	jal	80003554 <iput>
    return -1;
    80003bd8:	557d                	li	a0,-1
    80003bda:	b7f5                	j	80003bc6 <dirlink+0x78>
      panic("dirlink read");
    80003bdc:	00004517          	auipc	a0,0x4
    80003be0:	91c50513          	addi	a0,a0,-1764 # 800074f8 <etext+0x4f8>
    80003be4:	bfdfc0ef          	jal	800007e0 <panic>

0000000080003be8 <namei>:

struct inode*
namei(char *path)
{
    80003be8:	1101                	addi	sp,sp,-32
    80003bea:	ec06                	sd	ra,24(sp)
    80003bec:	e822                	sd	s0,16(sp)
    80003bee:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003bf0:	fe040613          	addi	a2,s0,-32
    80003bf4:	4581                	li	a1,0
    80003bf6:	e29ff0ef          	jal	80003a1e <namex>
}
    80003bfa:	60e2                	ld	ra,24(sp)
    80003bfc:	6442                	ld	s0,16(sp)
    80003bfe:	6105                	addi	sp,sp,32
    80003c00:	8082                	ret

0000000080003c02 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003c02:	1141                	addi	sp,sp,-16
    80003c04:	e406                	sd	ra,8(sp)
    80003c06:	e022                	sd	s0,0(sp)
    80003c08:	0800                	addi	s0,sp,16
    80003c0a:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003c0c:	4585                	li	a1,1
    80003c0e:	e11ff0ef          	jal	80003a1e <namex>
}
    80003c12:	60a2                	ld	ra,8(sp)
    80003c14:	6402                	ld	s0,0(sp)
    80003c16:	0141                	addi	sp,sp,16
    80003c18:	8082                	ret

0000000080003c1a <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003c1a:	1101                	addi	sp,sp,-32
    80003c1c:	ec06                	sd	ra,24(sp)
    80003c1e:	e822                	sd	s0,16(sp)
    80003c20:	e426                	sd	s1,8(sp)
    80003c22:	e04a                	sd	s2,0(sp)
    80003c24:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003c26:	0001f917          	auipc	s2,0x1f
    80003c2a:	15290913          	addi	s2,s2,338 # 80022d78 <log>
    80003c2e:	01892583          	lw	a1,24(s2)
    80003c32:	02492503          	lw	a0,36(s2)
    80003c36:	8d0ff0ef          	jal	80002d06 <bread>
    80003c3a:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003c3c:	02892603          	lw	a2,40(s2)
    80003c40:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003c42:	00c05f63          	blez	a2,80003c60 <write_head+0x46>
    80003c46:	0001f717          	auipc	a4,0x1f
    80003c4a:	15e70713          	addi	a4,a4,350 # 80022da4 <log+0x2c>
    80003c4e:	87aa                	mv	a5,a0
    80003c50:	060a                	slli	a2,a2,0x2
    80003c52:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003c54:	4314                	lw	a3,0(a4)
    80003c56:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003c58:	0711                	addi	a4,a4,4
    80003c5a:	0791                	addi	a5,a5,4
    80003c5c:	fec79ce3          	bne	a5,a2,80003c54 <write_head+0x3a>
  }
  bwrite(buf);
    80003c60:	8526                	mv	a0,s1
    80003c62:	97aff0ef          	jal	80002ddc <bwrite>
  brelse(buf);
    80003c66:	8526                	mv	a0,s1
    80003c68:	9a6ff0ef          	jal	80002e0e <brelse>
}
    80003c6c:	60e2                	ld	ra,24(sp)
    80003c6e:	6442                	ld	s0,16(sp)
    80003c70:	64a2                	ld	s1,8(sp)
    80003c72:	6902                	ld	s2,0(sp)
    80003c74:	6105                	addi	sp,sp,32
    80003c76:	8082                	ret

0000000080003c78 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003c78:	0001f797          	auipc	a5,0x1f
    80003c7c:	1287a783          	lw	a5,296(a5) # 80022da0 <log+0x28>
    80003c80:	0af05e63          	blez	a5,80003d3c <install_trans+0xc4>
{
    80003c84:	715d                	addi	sp,sp,-80
    80003c86:	e486                	sd	ra,72(sp)
    80003c88:	e0a2                	sd	s0,64(sp)
    80003c8a:	fc26                	sd	s1,56(sp)
    80003c8c:	f84a                	sd	s2,48(sp)
    80003c8e:	f44e                	sd	s3,40(sp)
    80003c90:	f052                	sd	s4,32(sp)
    80003c92:	ec56                	sd	s5,24(sp)
    80003c94:	e85a                	sd	s6,16(sp)
    80003c96:	e45e                	sd	s7,8(sp)
    80003c98:	0880                	addi	s0,sp,80
    80003c9a:	8b2a                	mv	s6,a0
    80003c9c:	0001fa97          	auipc	s5,0x1f
    80003ca0:	108a8a93          	addi	s5,s5,264 # 80022da4 <log+0x2c>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003ca4:	4981                	li	s3,0
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003ca6:	00004b97          	auipc	s7,0x4
    80003caa:	862b8b93          	addi	s7,s7,-1950 # 80007508 <etext+0x508>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003cae:	0001fa17          	auipc	s4,0x1f
    80003cb2:	0caa0a13          	addi	s4,s4,202 # 80022d78 <log>
    80003cb6:	a025                	j	80003cde <install_trans+0x66>
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003cb8:	000aa603          	lw	a2,0(s5)
    80003cbc:	85ce                	mv	a1,s3
    80003cbe:	855e                	mv	a0,s7
    80003cc0:	83bfc0ef          	jal	800004fa <printf>
    80003cc4:	a839                	j	80003ce2 <install_trans+0x6a>
    brelse(lbuf);
    80003cc6:	854a                	mv	a0,s2
    80003cc8:	946ff0ef          	jal	80002e0e <brelse>
    brelse(dbuf);
    80003ccc:	8526                	mv	a0,s1
    80003cce:	940ff0ef          	jal	80002e0e <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003cd2:	2985                	addiw	s3,s3,1
    80003cd4:	0a91                	addi	s5,s5,4
    80003cd6:	028a2783          	lw	a5,40(s4)
    80003cda:	04f9d663          	bge	s3,a5,80003d26 <install_trans+0xae>
    if(recovering) {
    80003cde:	fc0b1de3          	bnez	s6,80003cb8 <install_trans+0x40>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003ce2:	018a2583          	lw	a1,24(s4)
    80003ce6:	013585bb          	addw	a1,a1,s3
    80003cea:	2585                	addiw	a1,a1,1
    80003cec:	024a2503          	lw	a0,36(s4)
    80003cf0:	816ff0ef          	jal	80002d06 <bread>
    80003cf4:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80003cf6:	000aa583          	lw	a1,0(s5)
    80003cfa:	024a2503          	lw	a0,36(s4)
    80003cfe:	808ff0ef          	jal	80002d06 <bread>
    80003d02:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003d04:	40000613          	li	a2,1024
    80003d08:	05890593          	addi	a1,s2,88
    80003d0c:	05850513          	addi	a0,a0,88
    80003d10:	feffc0ef          	jal	80000cfe <memmove>
    bwrite(dbuf);  // write dst to disk
    80003d14:	8526                	mv	a0,s1
    80003d16:	8c6ff0ef          	jal	80002ddc <bwrite>
    if(recovering == 0)
    80003d1a:	fa0b16e3          	bnez	s6,80003cc6 <install_trans+0x4e>
      bunpin(dbuf);
    80003d1e:	8526                	mv	a0,s1
    80003d20:	9aaff0ef          	jal	80002eca <bunpin>
    80003d24:	b74d                	j	80003cc6 <install_trans+0x4e>
}
    80003d26:	60a6                	ld	ra,72(sp)
    80003d28:	6406                	ld	s0,64(sp)
    80003d2a:	74e2                	ld	s1,56(sp)
    80003d2c:	7942                	ld	s2,48(sp)
    80003d2e:	79a2                	ld	s3,40(sp)
    80003d30:	7a02                	ld	s4,32(sp)
    80003d32:	6ae2                	ld	s5,24(sp)
    80003d34:	6b42                	ld	s6,16(sp)
    80003d36:	6ba2                	ld	s7,8(sp)
    80003d38:	6161                	addi	sp,sp,80
    80003d3a:	8082                	ret
    80003d3c:	8082                	ret

0000000080003d3e <initlog>:
{
    80003d3e:	7179                	addi	sp,sp,-48
    80003d40:	f406                	sd	ra,40(sp)
    80003d42:	f022                	sd	s0,32(sp)
    80003d44:	ec26                	sd	s1,24(sp)
    80003d46:	e84a                	sd	s2,16(sp)
    80003d48:	e44e                	sd	s3,8(sp)
    80003d4a:	1800                	addi	s0,sp,48
    80003d4c:	892a                	mv	s2,a0
    80003d4e:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003d50:	0001f497          	auipc	s1,0x1f
    80003d54:	02848493          	addi	s1,s1,40 # 80022d78 <log>
    80003d58:	00003597          	auipc	a1,0x3
    80003d5c:	7d058593          	addi	a1,a1,2000 # 80007528 <etext+0x528>
    80003d60:	8526                	mv	a0,s1
    80003d62:	dedfc0ef          	jal	80000b4e <initlock>
  log.start = sb->logstart;
    80003d66:	0149a583          	lw	a1,20(s3)
    80003d6a:	cc8c                	sw	a1,24(s1)
  log.dev = dev;
    80003d6c:	0324a223          	sw	s2,36(s1)
  struct buf *buf = bread(log.dev, log.start);
    80003d70:	854a                	mv	a0,s2
    80003d72:	f95fe0ef          	jal	80002d06 <bread>
  log.lh.n = lh->n;
    80003d76:	4d30                	lw	a2,88(a0)
    80003d78:	d490                	sw	a2,40(s1)
  for (i = 0; i < log.lh.n; i++) {
    80003d7a:	00c05f63          	blez	a2,80003d98 <initlog+0x5a>
    80003d7e:	87aa                	mv	a5,a0
    80003d80:	0001f717          	auipc	a4,0x1f
    80003d84:	02470713          	addi	a4,a4,36 # 80022da4 <log+0x2c>
    80003d88:	060a                	slli	a2,a2,0x2
    80003d8a:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003d8c:	4ff4                	lw	a3,92(a5)
    80003d8e:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003d90:	0791                	addi	a5,a5,4
    80003d92:	0711                	addi	a4,a4,4
    80003d94:	fec79ce3          	bne	a5,a2,80003d8c <initlog+0x4e>
  brelse(buf);
    80003d98:	876ff0ef          	jal	80002e0e <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003d9c:	4505                	li	a0,1
    80003d9e:	edbff0ef          	jal	80003c78 <install_trans>
  log.lh.n = 0;
    80003da2:	0001f797          	auipc	a5,0x1f
    80003da6:	fe07af23          	sw	zero,-2(a5) # 80022da0 <log+0x28>
  write_head(); // clear the log
    80003daa:	e71ff0ef          	jal	80003c1a <write_head>
}
    80003dae:	70a2                	ld	ra,40(sp)
    80003db0:	7402                	ld	s0,32(sp)
    80003db2:	64e2                	ld	s1,24(sp)
    80003db4:	6942                	ld	s2,16(sp)
    80003db6:	69a2                	ld	s3,8(sp)
    80003db8:	6145                	addi	sp,sp,48
    80003dba:	8082                	ret

0000000080003dbc <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003dbc:	1101                	addi	sp,sp,-32
    80003dbe:	ec06                	sd	ra,24(sp)
    80003dc0:	e822                	sd	s0,16(sp)
    80003dc2:	e426                	sd	s1,8(sp)
    80003dc4:	e04a                	sd	s2,0(sp)
    80003dc6:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003dc8:	0001f517          	auipc	a0,0x1f
    80003dcc:	fb050513          	addi	a0,a0,-80 # 80022d78 <log>
    80003dd0:	dfffc0ef          	jal	80000bce <acquire>
  while(1){
    if(log.committing){
    80003dd4:	0001f497          	auipc	s1,0x1f
    80003dd8:	fa448493          	addi	s1,s1,-92 # 80022d78 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003ddc:	4979                	li	s2,30
    80003dde:	a029                	j	80003de8 <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003de0:	85a6                	mv	a1,s1
    80003de2:	8526                	mv	a0,s1
    80003de4:	a56fe0ef          	jal	8000203a <sleep>
    if(log.committing){
    80003de8:	509c                	lw	a5,32(s1)
    80003dea:	fbfd                	bnez	a5,80003de0 <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003dec:	4cd8                	lw	a4,28(s1)
    80003dee:	2705                	addiw	a4,a4,1
    80003df0:	0027179b          	slliw	a5,a4,0x2
    80003df4:	9fb9                	addw	a5,a5,a4
    80003df6:	0017979b          	slliw	a5,a5,0x1
    80003dfa:	5494                	lw	a3,40(s1)
    80003dfc:	9fb5                	addw	a5,a5,a3
    80003dfe:	00f95763          	bge	s2,a5,80003e0c <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80003e02:	85a6                	mv	a1,s1
    80003e04:	8526                	mv	a0,s1
    80003e06:	a34fe0ef          	jal	8000203a <sleep>
    80003e0a:	bff9                	j	80003de8 <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80003e0c:	0001f517          	auipc	a0,0x1f
    80003e10:	f6c50513          	addi	a0,a0,-148 # 80022d78 <log>
    80003e14:	cd58                	sw	a4,28(a0)
      release(&log.lock);
    80003e16:	e51fc0ef          	jal	80000c66 <release>
      break;
    }
  }
}
    80003e1a:	60e2                	ld	ra,24(sp)
    80003e1c:	6442                	ld	s0,16(sp)
    80003e1e:	64a2                	ld	s1,8(sp)
    80003e20:	6902                	ld	s2,0(sp)
    80003e22:	6105                	addi	sp,sp,32
    80003e24:	8082                	ret

0000000080003e26 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003e26:	7139                	addi	sp,sp,-64
    80003e28:	fc06                	sd	ra,56(sp)
    80003e2a:	f822                	sd	s0,48(sp)
    80003e2c:	f426                	sd	s1,40(sp)
    80003e2e:	f04a                	sd	s2,32(sp)
    80003e30:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003e32:	0001f497          	auipc	s1,0x1f
    80003e36:	f4648493          	addi	s1,s1,-186 # 80022d78 <log>
    80003e3a:	8526                	mv	a0,s1
    80003e3c:	d93fc0ef          	jal	80000bce <acquire>
  log.outstanding -= 1;
    80003e40:	4cdc                	lw	a5,28(s1)
    80003e42:	37fd                	addiw	a5,a5,-1
    80003e44:	0007891b          	sext.w	s2,a5
    80003e48:	ccdc                	sw	a5,28(s1)
  if(log.committing)
    80003e4a:	509c                	lw	a5,32(s1)
    80003e4c:	ef9d                	bnez	a5,80003e8a <end_op+0x64>
    panic("log.committing");
  if(log.outstanding == 0){
    80003e4e:	04091763          	bnez	s2,80003e9c <end_op+0x76>
    do_commit = 1;
    log.committing = 1;
    80003e52:	0001f497          	auipc	s1,0x1f
    80003e56:	f2648493          	addi	s1,s1,-218 # 80022d78 <log>
    80003e5a:	4785                	li	a5,1
    80003e5c:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003e5e:	8526                	mv	a0,s1
    80003e60:	e07fc0ef          	jal	80000c66 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003e64:	549c                	lw	a5,40(s1)
    80003e66:	04f04b63          	bgtz	a5,80003ebc <end_op+0x96>
    acquire(&log.lock);
    80003e6a:	0001f497          	auipc	s1,0x1f
    80003e6e:	f0e48493          	addi	s1,s1,-242 # 80022d78 <log>
    80003e72:	8526                	mv	a0,s1
    80003e74:	d5bfc0ef          	jal	80000bce <acquire>
    log.committing = 0;
    80003e78:	0204a023          	sw	zero,32(s1)
    wakeup(&log);
    80003e7c:	8526                	mv	a0,s1
    80003e7e:	a08fe0ef          	jal	80002086 <wakeup>
    release(&log.lock);
    80003e82:	8526                	mv	a0,s1
    80003e84:	de3fc0ef          	jal	80000c66 <release>
}
    80003e88:	a025                	j	80003eb0 <end_op+0x8a>
    80003e8a:	ec4e                	sd	s3,24(sp)
    80003e8c:	e852                	sd	s4,16(sp)
    80003e8e:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80003e90:	00003517          	auipc	a0,0x3
    80003e94:	6a050513          	addi	a0,a0,1696 # 80007530 <etext+0x530>
    80003e98:	949fc0ef          	jal	800007e0 <panic>
    wakeup(&log);
    80003e9c:	0001f497          	auipc	s1,0x1f
    80003ea0:	edc48493          	addi	s1,s1,-292 # 80022d78 <log>
    80003ea4:	8526                	mv	a0,s1
    80003ea6:	9e0fe0ef          	jal	80002086 <wakeup>
  release(&log.lock);
    80003eaa:	8526                	mv	a0,s1
    80003eac:	dbbfc0ef          	jal	80000c66 <release>
}
    80003eb0:	70e2                	ld	ra,56(sp)
    80003eb2:	7442                	ld	s0,48(sp)
    80003eb4:	74a2                	ld	s1,40(sp)
    80003eb6:	7902                	ld	s2,32(sp)
    80003eb8:	6121                	addi	sp,sp,64
    80003eba:	8082                	ret
    80003ebc:	ec4e                	sd	s3,24(sp)
    80003ebe:	e852                	sd	s4,16(sp)
    80003ec0:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003ec2:	0001fa97          	auipc	s5,0x1f
    80003ec6:	ee2a8a93          	addi	s5,s5,-286 # 80022da4 <log+0x2c>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80003eca:	0001fa17          	auipc	s4,0x1f
    80003ece:	eaea0a13          	addi	s4,s4,-338 # 80022d78 <log>
    80003ed2:	018a2583          	lw	a1,24(s4)
    80003ed6:	012585bb          	addw	a1,a1,s2
    80003eda:	2585                	addiw	a1,a1,1
    80003edc:	024a2503          	lw	a0,36(s4)
    80003ee0:	e27fe0ef          	jal	80002d06 <bread>
    80003ee4:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003ee6:	000aa583          	lw	a1,0(s5)
    80003eea:	024a2503          	lw	a0,36(s4)
    80003eee:	e19fe0ef          	jal	80002d06 <bread>
    80003ef2:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003ef4:	40000613          	li	a2,1024
    80003ef8:	05850593          	addi	a1,a0,88
    80003efc:	05848513          	addi	a0,s1,88
    80003f00:	dfffc0ef          	jal	80000cfe <memmove>
    bwrite(to);  // write the log
    80003f04:	8526                	mv	a0,s1
    80003f06:	ed7fe0ef          	jal	80002ddc <bwrite>
    brelse(from);
    80003f0a:	854e                	mv	a0,s3
    80003f0c:	f03fe0ef          	jal	80002e0e <brelse>
    brelse(to);
    80003f10:	8526                	mv	a0,s1
    80003f12:	efdfe0ef          	jal	80002e0e <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003f16:	2905                	addiw	s2,s2,1
    80003f18:	0a91                	addi	s5,s5,4
    80003f1a:	028a2783          	lw	a5,40(s4)
    80003f1e:	faf94ae3          	blt	s2,a5,80003ed2 <end_op+0xac>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    80003f22:	cf9ff0ef          	jal	80003c1a <write_head>
    install_trans(0); // Now install writes to home locations
    80003f26:	4501                	li	a0,0
    80003f28:	d51ff0ef          	jal	80003c78 <install_trans>
    log.lh.n = 0;
    80003f2c:	0001f797          	auipc	a5,0x1f
    80003f30:	e607aa23          	sw	zero,-396(a5) # 80022da0 <log+0x28>
    write_head();    // Erase the transaction from the log
    80003f34:	ce7ff0ef          	jal	80003c1a <write_head>
    80003f38:	69e2                	ld	s3,24(sp)
    80003f3a:	6a42                	ld	s4,16(sp)
    80003f3c:	6aa2                	ld	s5,8(sp)
    80003f3e:	b735                	j	80003e6a <end_op+0x44>

0000000080003f40 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80003f40:	1101                	addi	sp,sp,-32
    80003f42:	ec06                	sd	ra,24(sp)
    80003f44:	e822                	sd	s0,16(sp)
    80003f46:	e426                	sd	s1,8(sp)
    80003f48:	e04a                	sd	s2,0(sp)
    80003f4a:	1000                	addi	s0,sp,32
    80003f4c:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80003f4e:	0001f917          	auipc	s2,0x1f
    80003f52:	e2a90913          	addi	s2,s2,-470 # 80022d78 <log>
    80003f56:	854a                	mv	a0,s2
    80003f58:	c77fc0ef          	jal	80000bce <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80003f5c:	02892603          	lw	a2,40(s2)
    80003f60:	47f5                	li	a5,29
    80003f62:	04c7cc63          	blt	a5,a2,80003fba <log_write+0x7a>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003f66:	0001f797          	auipc	a5,0x1f
    80003f6a:	e2e7a783          	lw	a5,-466(a5) # 80022d94 <log+0x1c>
    80003f6e:	04f05c63          	blez	a5,80003fc6 <log_write+0x86>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80003f72:	4781                	li	a5,0
    80003f74:	04c05f63          	blez	a2,80003fd2 <log_write+0x92>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003f78:	44cc                	lw	a1,12(s1)
    80003f7a:	0001f717          	auipc	a4,0x1f
    80003f7e:	e2a70713          	addi	a4,a4,-470 # 80022da4 <log+0x2c>
  for (i = 0; i < log.lh.n; i++) {
    80003f82:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003f84:	4314                	lw	a3,0(a4)
    80003f86:	04b68663          	beq	a3,a1,80003fd2 <log_write+0x92>
  for (i = 0; i < log.lh.n; i++) {
    80003f8a:	2785                	addiw	a5,a5,1
    80003f8c:	0711                	addi	a4,a4,4
    80003f8e:	fef61be3          	bne	a2,a5,80003f84 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80003f92:	0621                	addi	a2,a2,8
    80003f94:	060a                	slli	a2,a2,0x2
    80003f96:	0001f797          	auipc	a5,0x1f
    80003f9a:	de278793          	addi	a5,a5,-542 # 80022d78 <log>
    80003f9e:	97b2                	add	a5,a5,a2
    80003fa0:	44d8                	lw	a4,12(s1)
    80003fa2:	c7d8                	sw	a4,12(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80003fa4:	8526                	mv	a0,s1
    80003fa6:	ef1fe0ef          	jal	80002e96 <bpin>
    log.lh.n++;
    80003faa:	0001f717          	auipc	a4,0x1f
    80003fae:	dce70713          	addi	a4,a4,-562 # 80022d78 <log>
    80003fb2:	571c                	lw	a5,40(a4)
    80003fb4:	2785                	addiw	a5,a5,1
    80003fb6:	d71c                	sw	a5,40(a4)
    80003fb8:	a80d                	j	80003fea <log_write+0xaa>
    panic("too big a transaction");
    80003fba:	00003517          	auipc	a0,0x3
    80003fbe:	58650513          	addi	a0,a0,1414 # 80007540 <etext+0x540>
    80003fc2:	81ffc0ef          	jal	800007e0 <panic>
    panic("log_write outside of trans");
    80003fc6:	00003517          	auipc	a0,0x3
    80003fca:	59250513          	addi	a0,a0,1426 # 80007558 <etext+0x558>
    80003fce:	813fc0ef          	jal	800007e0 <panic>
  log.lh.block[i] = b->blockno;
    80003fd2:	00878693          	addi	a3,a5,8
    80003fd6:	068a                	slli	a3,a3,0x2
    80003fd8:	0001f717          	auipc	a4,0x1f
    80003fdc:	da070713          	addi	a4,a4,-608 # 80022d78 <log>
    80003fe0:	9736                	add	a4,a4,a3
    80003fe2:	44d4                	lw	a3,12(s1)
    80003fe4:	c754                	sw	a3,12(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80003fe6:	faf60fe3          	beq	a2,a5,80003fa4 <log_write+0x64>
  }
  release(&log.lock);
    80003fea:	0001f517          	auipc	a0,0x1f
    80003fee:	d8e50513          	addi	a0,a0,-626 # 80022d78 <log>
    80003ff2:	c75fc0ef          	jal	80000c66 <release>
}
    80003ff6:	60e2                	ld	ra,24(sp)
    80003ff8:	6442                	ld	s0,16(sp)
    80003ffa:	64a2                	ld	s1,8(sp)
    80003ffc:	6902                	ld	s2,0(sp)
    80003ffe:	6105                	addi	sp,sp,32
    80004000:	8082                	ret

0000000080004002 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80004002:	1101                	addi	sp,sp,-32
    80004004:	ec06                	sd	ra,24(sp)
    80004006:	e822                	sd	s0,16(sp)
    80004008:	e426                	sd	s1,8(sp)
    8000400a:	e04a                	sd	s2,0(sp)
    8000400c:	1000                	addi	s0,sp,32
    8000400e:	84aa                	mv	s1,a0
    80004010:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80004012:	00003597          	auipc	a1,0x3
    80004016:	56658593          	addi	a1,a1,1382 # 80007578 <etext+0x578>
    8000401a:	0521                	addi	a0,a0,8
    8000401c:	b33fc0ef          	jal	80000b4e <initlock>
  lk->name = name;
    80004020:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80004024:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004028:	0204a423          	sw	zero,40(s1)
}
    8000402c:	60e2                	ld	ra,24(sp)
    8000402e:	6442                	ld	s0,16(sp)
    80004030:	64a2                	ld	s1,8(sp)
    80004032:	6902                	ld	s2,0(sp)
    80004034:	6105                	addi	sp,sp,32
    80004036:	8082                	ret

0000000080004038 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004038:	1101                	addi	sp,sp,-32
    8000403a:	ec06                	sd	ra,24(sp)
    8000403c:	e822                	sd	s0,16(sp)
    8000403e:	e426                	sd	s1,8(sp)
    80004040:	e04a                	sd	s2,0(sp)
    80004042:	1000                	addi	s0,sp,32
    80004044:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004046:	00850913          	addi	s2,a0,8
    8000404a:	854a                	mv	a0,s2
    8000404c:	b83fc0ef          	jal	80000bce <acquire>
  while (lk->locked) {
    80004050:	409c                	lw	a5,0(s1)
    80004052:	c799                	beqz	a5,80004060 <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    80004054:	85ca                	mv	a1,s2
    80004056:	8526                	mv	a0,s1
    80004058:	fe3fd0ef          	jal	8000203a <sleep>
  while (lk->locked) {
    8000405c:	409c                	lw	a5,0(s1)
    8000405e:	fbfd                	bnez	a5,80004054 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80004060:	4785                	li	a5,1
    80004062:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80004064:	86bfd0ef          	jal	800018ce <myproc>
    80004068:	591c                	lw	a5,48(a0)
    8000406a:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    8000406c:	854a                	mv	a0,s2
    8000406e:	bf9fc0ef          	jal	80000c66 <release>
}
    80004072:	60e2                	ld	ra,24(sp)
    80004074:	6442                	ld	s0,16(sp)
    80004076:	64a2                	ld	s1,8(sp)
    80004078:	6902                	ld	s2,0(sp)
    8000407a:	6105                	addi	sp,sp,32
    8000407c:	8082                	ret

000000008000407e <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    8000407e:	1101                	addi	sp,sp,-32
    80004080:	ec06                	sd	ra,24(sp)
    80004082:	e822                	sd	s0,16(sp)
    80004084:	e426                	sd	s1,8(sp)
    80004086:	e04a                	sd	s2,0(sp)
    80004088:	1000                	addi	s0,sp,32
    8000408a:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000408c:	00850913          	addi	s2,a0,8
    80004090:	854a                	mv	a0,s2
    80004092:	b3dfc0ef          	jal	80000bce <acquire>
  lk->locked = 0;
    80004096:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000409a:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    8000409e:	8526                	mv	a0,s1
    800040a0:	fe7fd0ef          	jal	80002086 <wakeup>
  release(&lk->lk);
    800040a4:	854a                	mv	a0,s2
    800040a6:	bc1fc0ef          	jal	80000c66 <release>
}
    800040aa:	60e2                	ld	ra,24(sp)
    800040ac:	6442                	ld	s0,16(sp)
    800040ae:	64a2                	ld	s1,8(sp)
    800040b0:	6902                	ld	s2,0(sp)
    800040b2:	6105                	addi	sp,sp,32
    800040b4:	8082                	ret

00000000800040b6 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800040b6:	7179                	addi	sp,sp,-48
    800040b8:	f406                	sd	ra,40(sp)
    800040ba:	f022                	sd	s0,32(sp)
    800040bc:	ec26                	sd	s1,24(sp)
    800040be:	e84a                	sd	s2,16(sp)
    800040c0:	1800                	addi	s0,sp,48
    800040c2:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    800040c4:	00850913          	addi	s2,a0,8
    800040c8:	854a                	mv	a0,s2
    800040ca:	b05fc0ef          	jal	80000bce <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    800040ce:	409c                	lw	a5,0(s1)
    800040d0:	ef81                	bnez	a5,800040e8 <holdingsleep+0x32>
    800040d2:	4481                	li	s1,0
  release(&lk->lk);
    800040d4:	854a                	mv	a0,s2
    800040d6:	b91fc0ef          	jal	80000c66 <release>
  return r;
}
    800040da:	8526                	mv	a0,s1
    800040dc:	70a2                	ld	ra,40(sp)
    800040de:	7402                	ld	s0,32(sp)
    800040e0:	64e2                	ld	s1,24(sp)
    800040e2:	6942                	ld	s2,16(sp)
    800040e4:	6145                	addi	sp,sp,48
    800040e6:	8082                	ret
    800040e8:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    800040ea:	0284a983          	lw	s3,40(s1)
    800040ee:	fe0fd0ef          	jal	800018ce <myproc>
    800040f2:	5904                	lw	s1,48(a0)
    800040f4:	413484b3          	sub	s1,s1,s3
    800040f8:	0014b493          	seqz	s1,s1
    800040fc:	69a2                	ld	s3,8(sp)
    800040fe:	bfd9                	j	800040d4 <holdingsleep+0x1e>

0000000080004100 <fileinit>:
  uint64 count;
} readcount;

void
fileinit(void)
{
    80004100:	1101                	addi	sp,sp,-32
    80004102:	ec06                	sd	ra,24(sp)
    80004104:	e822                	sd	s0,16(sp)
    80004106:	e426                	sd	s1,8(sp)
    80004108:	1000                	addi	s0,sp,32
  initlock(&ftable.lock, "ftable");
    8000410a:	00003597          	auipc	a1,0x3
    8000410e:	47e58593          	addi	a1,a1,1150 # 80007588 <etext+0x588>
    80004112:	0001f517          	auipc	a0,0x1f
    80004116:	dce50513          	addi	a0,a0,-562 # 80022ee0 <ftable>
    8000411a:	a35fc0ef          	jal	80000b4e <initlock>
  initlock(&readcount.lock, "readcount");
    8000411e:	0001f497          	auipc	s1,0x1f
    80004122:	d0248493          	addi	s1,s1,-766 # 80022e20 <readcount>
    80004126:	00003597          	auipc	a1,0x3
    8000412a:	46a58593          	addi	a1,a1,1130 # 80007590 <etext+0x590>
    8000412e:	8526                	mv	a0,s1
    80004130:	a1ffc0ef          	jal	80000b4e <initlock>
  readcount.count = 0;
    80004134:	0004bc23          	sd	zero,24(s1)
}
    80004138:	60e2                	ld	ra,24(sp)
    8000413a:	6442                	ld	s0,16(sp)
    8000413c:	64a2                	ld	s1,8(sp)
    8000413e:	6105                	addi	sp,sp,32
    80004140:	8082                	ret

0000000080004142 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80004142:	1101                	addi	sp,sp,-32
    80004144:	ec06                	sd	ra,24(sp)
    80004146:	e822                	sd	s0,16(sp)
    80004148:	e426                	sd	s1,8(sp)
    8000414a:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    8000414c:	0001f517          	auipc	a0,0x1f
    80004150:	d9450513          	addi	a0,a0,-620 # 80022ee0 <ftable>
    80004154:	a7bfc0ef          	jal	80000bce <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80004158:	0001f497          	auipc	s1,0x1f
    8000415c:	da048493          	addi	s1,s1,-608 # 80022ef8 <ftable+0x18>
    80004160:	00020717          	auipc	a4,0x20
    80004164:	d3870713          	addi	a4,a4,-712 # 80023e98 <disk>
    if(f->ref == 0){
    80004168:	40dc                	lw	a5,4(s1)
    8000416a:	cf89                	beqz	a5,80004184 <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    8000416c:	02848493          	addi	s1,s1,40
    80004170:	fee49ce3          	bne	s1,a4,80004168 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004174:	0001f517          	auipc	a0,0x1f
    80004178:	d6c50513          	addi	a0,a0,-660 # 80022ee0 <ftable>
    8000417c:	aebfc0ef          	jal	80000c66 <release>
  return 0;
    80004180:	4481                	li	s1,0
    80004182:	a809                	j	80004194 <filealloc+0x52>
      f->ref = 1;
    80004184:	4785                	li	a5,1
    80004186:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80004188:	0001f517          	auipc	a0,0x1f
    8000418c:	d5850513          	addi	a0,a0,-680 # 80022ee0 <ftable>
    80004190:	ad7fc0ef          	jal	80000c66 <release>
}
    80004194:	8526                	mv	a0,s1
    80004196:	60e2                	ld	ra,24(sp)
    80004198:	6442                	ld	s0,16(sp)
    8000419a:	64a2                	ld	s1,8(sp)
    8000419c:	6105                	addi	sp,sp,32
    8000419e:	8082                	ret

00000000800041a0 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    800041a0:	1101                	addi	sp,sp,-32
    800041a2:	ec06                	sd	ra,24(sp)
    800041a4:	e822                	sd	s0,16(sp)
    800041a6:	e426                	sd	s1,8(sp)
    800041a8:	1000                	addi	s0,sp,32
    800041aa:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800041ac:	0001f517          	auipc	a0,0x1f
    800041b0:	d3450513          	addi	a0,a0,-716 # 80022ee0 <ftable>
    800041b4:	a1bfc0ef          	jal	80000bce <acquire>
  if(f->ref < 1)
    800041b8:	40dc                	lw	a5,4(s1)
    800041ba:	02f05063          	blez	a5,800041da <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800041be:	2785                	addiw	a5,a5,1
    800041c0:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800041c2:	0001f517          	auipc	a0,0x1f
    800041c6:	d1e50513          	addi	a0,a0,-738 # 80022ee0 <ftable>
    800041ca:	a9dfc0ef          	jal	80000c66 <release>
  return f;
}
    800041ce:	8526                	mv	a0,s1
    800041d0:	60e2                	ld	ra,24(sp)
    800041d2:	6442                	ld	s0,16(sp)
    800041d4:	64a2                	ld	s1,8(sp)
    800041d6:	6105                	addi	sp,sp,32
    800041d8:	8082                	ret
    panic("filedup");
    800041da:	00003517          	auipc	a0,0x3
    800041de:	3c650513          	addi	a0,a0,966 # 800075a0 <etext+0x5a0>
    800041e2:	dfefc0ef          	jal	800007e0 <panic>

00000000800041e6 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    800041e6:	7139                	addi	sp,sp,-64
    800041e8:	fc06                	sd	ra,56(sp)
    800041ea:	f822                	sd	s0,48(sp)
    800041ec:	f426                	sd	s1,40(sp)
    800041ee:	0080                	addi	s0,sp,64
    800041f0:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    800041f2:	0001f517          	auipc	a0,0x1f
    800041f6:	cee50513          	addi	a0,a0,-786 # 80022ee0 <ftable>
    800041fa:	9d5fc0ef          	jal	80000bce <acquire>
  if(f->ref < 1)
    800041fe:	40dc                	lw	a5,4(s1)
    80004200:	04f05a63          	blez	a5,80004254 <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    80004204:	37fd                	addiw	a5,a5,-1
    80004206:	0007871b          	sext.w	a4,a5
    8000420a:	c0dc                	sw	a5,4(s1)
    8000420c:	04e04e63          	bgtz	a4,80004268 <fileclose+0x82>
    80004210:	f04a                	sd	s2,32(sp)
    80004212:	ec4e                	sd	s3,24(sp)
    80004214:	e852                	sd	s4,16(sp)
    80004216:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004218:	0004a903          	lw	s2,0(s1)
    8000421c:	0094ca83          	lbu	s5,9(s1)
    80004220:	0104ba03          	ld	s4,16(s1)
    80004224:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80004228:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    8000422c:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004230:	0001f517          	auipc	a0,0x1f
    80004234:	cb050513          	addi	a0,a0,-848 # 80022ee0 <ftable>
    80004238:	a2ffc0ef          	jal	80000c66 <release>

  if(ff.type == FD_PIPE){
    8000423c:	4785                	li	a5,1
    8000423e:	04f90063          	beq	s2,a5,8000427e <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80004242:	3979                	addiw	s2,s2,-2
    80004244:	4785                	li	a5,1
    80004246:	0527f563          	bgeu	a5,s2,80004290 <fileclose+0xaa>
    8000424a:	7902                	ld	s2,32(sp)
    8000424c:	69e2                	ld	s3,24(sp)
    8000424e:	6a42                	ld	s4,16(sp)
    80004250:	6aa2                	ld	s5,8(sp)
    80004252:	a00d                	j	80004274 <fileclose+0x8e>
    80004254:	f04a                	sd	s2,32(sp)
    80004256:	ec4e                	sd	s3,24(sp)
    80004258:	e852                	sd	s4,16(sp)
    8000425a:	e456                	sd	s5,8(sp)
    panic("fileclose");
    8000425c:	00003517          	auipc	a0,0x3
    80004260:	34c50513          	addi	a0,a0,844 # 800075a8 <etext+0x5a8>
    80004264:	d7cfc0ef          	jal	800007e0 <panic>
    release(&ftable.lock);
    80004268:	0001f517          	auipc	a0,0x1f
    8000426c:	c7850513          	addi	a0,a0,-904 # 80022ee0 <ftable>
    80004270:	9f7fc0ef          	jal	80000c66 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80004274:	70e2                	ld	ra,56(sp)
    80004276:	7442                	ld	s0,48(sp)
    80004278:	74a2                	ld	s1,40(sp)
    8000427a:	6121                	addi	sp,sp,64
    8000427c:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    8000427e:	85d6                	mv	a1,s5
    80004280:	8552                	mv	a0,s4
    80004282:	352000ef          	jal	800045d4 <pipeclose>
    80004286:	7902                	ld	s2,32(sp)
    80004288:	69e2                	ld	s3,24(sp)
    8000428a:	6a42                	ld	s4,16(sp)
    8000428c:	6aa2                	ld	s5,8(sp)
    8000428e:	b7dd                	j	80004274 <fileclose+0x8e>
    begin_op();
    80004290:	b2dff0ef          	jal	80003dbc <begin_op>
    iput(ff.ip);
    80004294:	854e                	mv	a0,s3
    80004296:	abeff0ef          	jal	80003554 <iput>
    end_op();
    8000429a:	b8dff0ef          	jal	80003e26 <end_op>
    8000429e:	7902                	ld	s2,32(sp)
    800042a0:	69e2                	ld	s3,24(sp)
    800042a2:	6a42                	ld	s4,16(sp)
    800042a4:	6aa2                	ld	s5,8(sp)
    800042a6:	b7f9                	j	80004274 <fileclose+0x8e>

00000000800042a8 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800042a8:	715d                	addi	sp,sp,-80
    800042aa:	e486                	sd	ra,72(sp)
    800042ac:	e0a2                	sd	s0,64(sp)
    800042ae:	fc26                	sd	s1,56(sp)
    800042b0:	f44e                	sd	s3,40(sp)
    800042b2:	0880                	addi	s0,sp,80
    800042b4:	84aa                	mv	s1,a0
    800042b6:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    800042b8:	e16fd0ef          	jal	800018ce <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    800042bc:	409c                	lw	a5,0(s1)
    800042be:	37f9                	addiw	a5,a5,-2
    800042c0:	4705                	li	a4,1
    800042c2:	04f76063          	bltu	a4,a5,80004302 <filestat+0x5a>
    800042c6:	f84a                	sd	s2,48(sp)
    800042c8:	892a                	mv	s2,a0
    ilock(f->ip);
    800042ca:	6c88                	ld	a0,24(s1)
    800042cc:	906ff0ef          	jal	800033d2 <ilock>
    stati(f->ip, &st);
    800042d0:	fb840593          	addi	a1,s0,-72
    800042d4:	6c88                	ld	a0,24(s1)
    800042d6:	c62ff0ef          	jal	80003738 <stati>
    iunlock(f->ip);
    800042da:	6c88                	ld	a0,24(s1)
    800042dc:	9a4ff0ef          	jal	80003480 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    800042e0:	46e1                	li	a3,24
    800042e2:	fb840613          	addi	a2,s0,-72
    800042e6:	85ce                	mv	a1,s3
    800042e8:	05093503          	ld	a0,80(s2)
    800042ec:	af6fd0ef          	jal	800015e2 <copyout>
    800042f0:	41f5551b          	sraiw	a0,a0,0x1f
    800042f4:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800042f6:	60a6                	ld	ra,72(sp)
    800042f8:	6406                	ld	s0,64(sp)
    800042fa:	74e2                	ld	s1,56(sp)
    800042fc:	79a2                	ld	s3,40(sp)
    800042fe:	6161                	addi	sp,sp,80
    80004300:	8082                	ret
  return -1;
    80004302:	557d                	li	a0,-1
    80004304:	bfcd                	j	800042f6 <filestat+0x4e>

0000000080004306 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004306:	7179                	addi	sp,sp,-48
    80004308:	f406                	sd	ra,40(sp)
    8000430a:	f022                	sd	s0,32(sp)
    8000430c:	e84a                	sd	s2,16(sp)
    8000430e:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80004310:	00854783          	lbu	a5,8(a0)
    80004314:	cfc5                	beqz	a5,800043cc <fileread+0xc6>
    80004316:	ec26                	sd	s1,24(sp)
    80004318:	e44e                	sd	s3,8(sp)
    8000431a:	84aa                	mv	s1,a0
    8000431c:	89ae                	mv	s3,a1
    8000431e:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80004320:	411c                	lw	a5,0(a0)
    80004322:	4705                	li	a4,1
    80004324:	04e78563          	beq	a5,a4,8000436e <fileread+0x68>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004328:	470d                	li	a4,3
    8000432a:	04e78763          	beq	a5,a4,80004378 <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    8000432e:	4709                	li	a4,2
    80004330:	06e79863          	bne	a5,a4,800043a0 <fileread+0x9a>
    ilock(f->ip);
    80004334:	6d08                	ld	a0,24(a0)
    80004336:	89cff0ef          	jal	800033d2 <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    8000433a:	874a                	mv	a4,s2
    8000433c:	5094                	lw	a3,32(s1)
    8000433e:	864e                	mv	a2,s3
    80004340:	4585                	li	a1,1
    80004342:	6c88                	ld	a0,24(s1)
    80004344:	c1eff0ef          	jal	80003762 <readi>
    80004348:	892a                	mv	s2,a0
    8000434a:	00a05563          	blez	a0,80004354 <fileread+0x4e>
      f->off += r;
    8000434e:	509c                	lw	a5,32(s1)
    80004350:	9fa9                	addw	a5,a5,a0
    80004352:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004354:	6c88                	ld	a0,24(s1)
    80004356:	92aff0ef          	jal	80003480 <iunlock>
  } else {
    panic("fileread");
  }

  // Update global read count if bytes were successfully read
  if(r > 0) {
    8000435a:	05204963          	bgtz	s2,800043ac <fileread+0xa6>
    8000435e:	64e2                	ld	s1,24(sp)
    80004360:	69a2                	ld	s3,8(sp)
    readcount.count += r;
    release(&readcount.lock);
  }

  return r;
}
    80004362:	854a                	mv	a0,s2
    80004364:	70a2                	ld	ra,40(sp)
    80004366:	7402                	ld	s0,32(sp)
    80004368:	6942                	ld	s2,16(sp)
    8000436a:	6145                	addi	sp,sp,48
    8000436c:	8082                	ret
    r = piperead(f->pipe, addr, n);
    8000436e:	6908                	ld	a0,16(a0)
    80004370:	3a0000ef          	jal	80004710 <piperead>
    80004374:	892a                	mv	s2,a0
    80004376:	b7d5                	j	8000435a <fileread+0x54>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004378:	02451783          	lh	a5,36(a0)
    8000437c:	03079693          	slli	a3,a5,0x30
    80004380:	92c1                	srli	a3,a3,0x30
    80004382:	4725                	li	a4,9
    80004384:	04d76663          	bltu	a4,a3,800043d0 <fileread+0xca>
    80004388:	0792                	slli	a5,a5,0x4
    8000438a:	0001f717          	auipc	a4,0x1f
    8000438e:	a9670713          	addi	a4,a4,-1386 # 80022e20 <readcount>
    80004392:	97ba                	add	a5,a5,a4
    80004394:	739c                	ld	a5,32(a5)
    80004396:	c3a9                	beqz	a5,800043d8 <fileread+0xd2>
    r = devsw[f->major].read(1, addr, n);
    80004398:	4505                	li	a0,1
    8000439a:	9782                	jalr	a5
    8000439c:	892a                	mv	s2,a0
    8000439e:	bf75                	j	8000435a <fileread+0x54>
    panic("fileread");
    800043a0:	00003517          	auipc	a0,0x3
    800043a4:	21850513          	addi	a0,a0,536 # 800075b8 <etext+0x5b8>
    800043a8:	c38fc0ef          	jal	800007e0 <panic>
    acquire(&readcount.lock);
    800043ac:	0001f497          	auipc	s1,0x1f
    800043b0:	a7448493          	addi	s1,s1,-1420 # 80022e20 <readcount>
    800043b4:	8526                	mv	a0,s1
    800043b6:	819fc0ef          	jal	80000bce <acquire>
    readcount.count += r;
    800043ba:	6c9c                	ld	a5,24(s1)
    800043bc:	97ca                	add	a5,a5,s2
    800043be:	ec9c                	sd	a5,24(s1)
    release(&readcount.lock);
    800043c0:	8526                	mv	a0,s1
    800043c2:	8a5fc0ef          	jal	80000c66 <release>
    800043c6:	64e2                	ld	s1,24(sp)
    800043c8:	69a2                	ld	s3,8(sp)
    800043ca:	bf61                	j	80004362 <fileread+0x5c>
    return -1;
    800043cc:	597d                	li	s2,-1
    800043ce:	bf51                	j	80004362 <fileread+0x5c>
      return -1;
    800043d0:	597d                	li	s2,-1
    800043d2:	64e2                	ld	s1,24(sp)
    800043d4:	69a2                	ld	s3,8(sp)
    800043d6:	b771                	j	80004362 <fileread+0x5c>
    800043d8:	597d                	li	s2,-1
    800043da:	64e2                	ld	s1,24(sp)
    800043dc:	69a2                	ld	s3,8(sp)
    800043de:	b751                	j	80004362 <fileread+0x5c>

00000000800043e0 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    800043e0:	00954783          	lbu	a5,9(a0)
    800043e4:	10078b63          	beqz	a5,800044fa <filewrite+0x11a>
{
    800043e8:	715d                	addi	sp,sp,-80
    800043ea:	e486                	sd	ra,72(sp)
    800043ec:	e0a2                	sd	s0,64(sp)
    800043ee:	f84a                	sd	s2,48(sp)
    800043f0:	f052                	sd	s4,32(sp)
    800043f2:	e85a                	sd	s6,16(sp)
    800043f4:	0880                	addi	s0,sp,80
    800043f6:	892a                	mv	s2,a0
    800043f8:	8b2e                	mv	s6,a1
    800043fa:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    800043fc:	411c                	lw	a5,0(a0)
    800043fe:	4705                	li	a4,1
    80004400:	02e78763          	beq	a5,a4,8000442e <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004404:	470d                	li	a4,3
    80004406:	02e78863          	beq	a5,a4,80004436 <filewrite+0x56>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    8000440a:	4709                	li	a4,2
    8000440c:	0ce79c63          	bne	a5,a4,800044e4 <filewrite+0x104>
    80004410:	f44e                	sd	s3,40(sp)
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80004412:	0ac05863          	blez	a2,800044c2 <filewrite+0xe2>
    80004416:	fc26                	sd	s1,56(sp)
    80004418:	ec56                	sd	s5,24(sp)
    8000441a:	e45e                	sd	s7,8(sp)
    8000441c:	e062                	sd	s8,0(sp)
    int i = 0;
    8000441e:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    80004420:	6b85                	lui	s7,0x1
    80004422:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80004426:	6c05                	lui	s8,0x1
    80004428:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    8000442c:	a8b5                	j	800044a8 <filewrite+0xc8>
    ret = pipewrite(f->pipe, addr, n);
    8000442e:	6908                	ld	a0,16(a0)
    80004430:	1fc000ef          	jal	8000462c <pipewrite>
    80004434:	a04d                	j	800044d6 <filewrite+0xf6>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004436:	02451783          	lh	a5,36(a0)
    8000443a:	03079693          	slli	a3,a5,0x30
    8000443e:	92c1                	srli	a3,a3,0x30
    80004440:	4725                	li	a4,9
    80004442:	0ad76e63          	bltu	a4,a3,800044fe <filewrite+0x11e>
    80004446:	0792                	slli	a5,a5,0x4
    80004448:	0001f717          	auipc	a4,0x1f
    8000444c:	9d870713          	addi	a4,a4,-1576 # 80022e20 <readcount>
    80004450:	97ba                	add	a5,a5,a4
    80004452:	779c                	ld	a5,40(a5)
    80004454:	c7dd                	beqz	a5,80004502 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80004456:	4505                	li	a0,1
    80004458:	9782                	jalr	a5
    8000445a:	a8b5                	j	800044d6 <filewrite+0xf6>
      if(n1 > max)
    8000445c:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    80004460:	95dff0ef          	jal	80003dbc <begin_op>
      ilock(f->ip);
    80004464:	01893503          	ld	a0,24(s2)
    80004468:	f6bfe0ef          	jal	800033d2 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    8000446c:	8756                	mv	a4,s5
    8000446e:	02092683          	lw	a3,32(s2)
    80004472:	01698633          	add	a2,s3,s6
    80004476:	4585                	li	a1,1
    80004478:	01893503          	ld	a0,24(s2)
    8000447c:	be2ff0ef          	jal	8000385e <writei>
    80004480:	84aa                	mv	s1,a0
    80004482:	00a05763          	blez	a0,80004490 <filewrite+0xb0>
        f->off += r;
    80004486:	02092783          	lw	a5,32(s2)
    8000448a:	9fa9                	addw	a5,a5,a0
    8000448c:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004490:	01893503          	ld	a0,24(s2)
    80004494:	fedfe0ef          	jal	80003480 <iunlock>
      end_op();
    80004498:	98fff0ef          	jal	80003e26 <end_op>

      if(r != n1){
    8000449c:	029a9563          	bne	s5,s1,800044c6 <filewrite+0xe6>
        // error from writei
        break;
      }
      i += r;
    800044a0:	013489bb          	addw	s3,s1,s3
    while(i < n){
    800044a4:	0149da63          	bge	s3,s4,800044b8 <filewrite+0xd8>
      int n1 = n - i;
    800044a8:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    800044ac:	0004879b          	sext.w	a5,s1
    800044b0:	fafbd6e3          	bge	s7,a5,8000445c <filewrite+0x7c>
    800044b4:	84e2                	mv	s1,s8
    800044b6:	b75d                	j	8000445c <filewrite+0x7c>
    800044b8:	74e2                	ld	s1,56(sp)
    800044ba:	6ae2                	ld	s5,24(sp)
    800044bc:	6ba2                	ld	s7,8(sp)
    800044be:	6c02                	ld	s8,0(sp)
    800044c0:	a039                	j	800044ce <filewrite+0xee>
    int i = 0;
    800044c2:	4981                	li	s3,0
    800044c4:	a029                	j	800044ce <filewrite+0xee>
    800044c6:	74e2                	ld	s1,56(sp)
    800044c8:	6ae2                	ld	s5,24(sp)
    800044ca:	6ba2                	ld	s7,8(sp)
    800044cc:	6c02                	ld	s8,0(sp)
    }
    ret = (i == n ? n : -1);
    800044ce:	033a1c63          	bne	s4,s3,80004506 <filewrite+0x126>
    800044d2:	8552                	mv	a0,s4
    800044d4:	79a2                	ld	s3,40(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    800044d6:	60a6                	ld	ra,72(sp)
    800044d8:	6406                	ld	s0,64(sp)
    800044da:	7942                	ld	s2,48(sp)
    800044dc:	7a02                	ld	s4,32(sp)
    800044de:	6b42                	ld	s6,16(sp)
    800044e0:	6161                	addi	sp,sp,80
    800044e2:	8082                	ret
    800044e4:	fc26                	sd	s1,56(sp)
    800044e6:	f44e                	sd	s3,40(sp)
    800044e8:	ec56                	sd	s5,24(sp)
    800044ea:	e45e                	sd	s7,8(sp)
    800044ec:	e062                	sd	s8,0(sp)
    panic("filewrite");
    800044ee:	00003517          	auipc	a0,0x3
    800044f2:	0da50513          	addi	a0,a0,218 # 800075c8 <etext+0x5c8>
    800044f6:	aeafc0ef          	jal	800007e0 <panic>
    return -1;
    800044fa:	557d                	li	a0,-1
}
    800044fc:	8082                	ret
      return -1;
    800044fe:	557d                	li	a0,-1
    80004500:	bfd9                	j	800044d6 <filewrite+0xf6>
    80004502:	557d                	li	a0,-1
    80004504:	bfc9                	j	800044d6 <filewrite+0xf6>
    ret = (i == n ? n : -1);
    80004506:	557d                	li	a0,-1
    80004508:	79a2                	ld	s3,40(sp)
    8000450a:	b7f1                	j	800044d6 <filewrite+0xf6>

000000008000450c <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    8000450c:	7179                	addi	sp,sp,-48
    8000450e:	f406                	sd	ra,40(sp)
    80004510:	f022                	sd	s0,32(sp)
    80004512:	ec26                	sd	s1,24(sp)
    80004514:	e052                	sd	s4,0(sp)
    80004516:	1800                	addi	s0,sp,48
    80004518:	84aa                	mv	s1,a0
    8000451a:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    8000451c:	0005b023          	sd	zero,0(a1)
    80004520:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004524:	c1fff0ef          	jal	80004142 <filealloc>
    80004528:	e088                	sd	a0,0(s1)
    8000452a:	c549                	beqz	a0,800045b4 <pipealloc+0xa8>
    8000452c:	c17ff0ef          	jal	80004142 <filealloc>
    80004530:	00aa3023          	sd	a0,0(s4)
    80004534:	cd25                	beqz	a0,800045ac <pipealloc+0xa0>
    80004536:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80004538:	dc6fc0ef          	jal	80000afe <kalloc>
    8000453c:	892a                	mv	s2,a0
    8000453e:	c12d                	beqz	a0,800045a0 <pipealloc+0x94>
    80004540:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004542:	4985                	li	s3,1
    80004544:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004548:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    8000454c:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004550:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004554:	00003597          	auipc	a1,0x3
    80004558:	08458593          	addi	a1,a1,132 # 800075d8 <etext+0x5d8>
    8000455c:	df2fc0ef          	jal	80000b4e <initlock>
  (*f0)->type = FD_PIPE;
    80004560:	609c                	ld	a5,0(s1)
    80004562:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004566:	609c                	ld	a5,0(s1)
    80004568:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    8000456c:	609c                	ld	a5,0(s1)
    8000456e:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004572:	609c                	ld	a5,0(s1)
    80004574:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004578:	000a3783          	ld	a5,0(s4)
    8000457c:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004580:	000a3783          	ld	a5,0(s4)
    80004584:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004588:	000a3783          	ld	a5,0(s4)
    8000458c:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004590:	000a3783          	ld	a5,0(s4)
    80004594:	0127b823          	sd	s2,16(a5)
  return 0;
    80004598:	4501                	li	a0,0
    8000459a:	6942                	ld	s2,16(sp)
    8000459c:	69a2                	ld	s3,8(sp)
    8000459e:	a01d                	j	800045c4 <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    800045a0:	6088                	ld	a0,0(s1)
    800045a2:	c119                	beqz	a0,800045a8 <pipealloc+0x9c>
    800045a4:	6942                	ld	s2,16(sp)
    800045a6:	a029                	j	800045b0 <pipealloc+0xa4>
    800045a8:	6942                	ld	s2,16(sp)
    800045aa:	a029                	j	800045b4 <pipealloc+0xa8>
    800045ac:	6088                	ld	a0,0(s1)
    800045ae:	c10d                	beqz	a0,800045d0 <pipealloc+0xc4>
    fileclose(*f0);
    800045b0:	c37ff0ef          	jal	800041e6 <fileclose>
  if(*f1)
    800045b4:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    800045b8:	557d                	li	a0,-1
  if(*f1)
    800045ba:	c789                	beqz	a5,800045c4 <pipealloc+0xb8>
    fileclose(*f1);
    800045bc:	853e                	mv	a0,a5
    800045be:	c29ff0ef          	jal	800041e6 <fileclose>
  return -1;
    800045c2:	557d                	li	a0,-1
}
    800045c4:	70a2                	ld	ra,40(sp)
    800045c6:	7402                	ld	s0,32(sp)
    800045c8:	64e2                	ld	s1,24(sp)
    800045ca:	6a02                	ld	s4,0(sp)
    800045cc:	6145                	addi	sp,sp,48
    800045ce:	8082                	ret
  return -1;
    800045d0:	557d                	li	a0,-1
    800045d2:	bfcd                	j	800045c4 <pipealloc+0xb8>

00000000800045d4 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    800045d4:	1101                	addi	sp,sp,-32
    800045d6:	ec06                	sd	ra,24(sp)
    800045d8:	e822                	sd	s0,16(sp)
    800045da:	e426                	sd	s1,8(sp)
    800045dc:	e04a                	sd	s2,0(sp)
    800045de:	1000                	addi	s0,sp,32
    800045e0:	84aa                	mv	s1,a0
    800045e2:	892e                	mv	s2,a1
  acquire(&pi->lock);
    800045e4:	deafc0ef          	jal	80000bce <acquire>
  if(writable){
    800045e8:	02090763          	beqz	s2,80004616 <pipeclose+0x42>
    pi->writeopen = 0;
    800045ec:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    800045f0:	21848513          	addi	a0,s1,536
    800045f4:	a93fd0ef          	jal	80002086 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    800045f8:	2204b783          	ld	a5,544(s1)
    800045fc:	e785                	bnez	a5,80004624 <pipeclose+0x50>
    release(&pi->lock);
    800045fe:	8526                	mv	a0,s1
    80004600:	e66fc0ef          	jal	80000c66 <release>
    kfree((char*)pi);
    80004604:	8526                	mv	a0,s1
    80004606:	c16fc0ef          	jal	80000a1c <kfree>
  } else
    release(&pi->lock);
}
    8000460a:	60e2                	ld	ra,24(sp)
    8000460c:	6442                	ld	s0,16(sp)
    8000460e:	64a2                	ld	s1,8(sp)
    80004610:	6902                	ld	s2,0(sp)
    80004612:	6105                	addi	sp,sp,32
    80004614:	8082                	ret
    pi->readopen = 0;
    80004616:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    8000461a:	21c48513          	addi	a0,s1,540
    8000461e:	a69fd0ef          	jal	80002086 <wakeup>
    80004622:	bfd9                	j	800045f8 <pipeclose+0x24>
    release(&pi->lock);
    80004624:	8526                	mv	a0,s1
    80004626:	e40fc0ef          	jal	80000c66 <release>
}
    8000462a:	b7c5                	j	8000460a <pipeclose+0x36>

000000008000462c <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    8000462c:	711d                	addi	sp,sp,-96
    8000462e:	ec86                	sd	ra,88(sp)
    80004630:	e8a2                	sd	s0,80(sp)
    80004632:	e4a6                	sd	s1,72(sp)
    80004634:	e0ca                	sd	s2,64(sp)
    80004636:	fc4e                	sd	s3,56(sp)
    80004638:	f852                	sd	s4,48(sp)
    8000463a:	f456                	sd	s5,40(sp)
    8000463c:	1080                	addi	s0,sp,96
    8000463e:	84aa                	mv	s1,a0
    80004640:	8aae                	mv	s5,a1
    80004642:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004644:	a8afd0ef          	jal	800018ce <myproc>
    80004648:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    8000464a:	8526                	mv	a0,s1
    8000464c:	d82fc0ef          	jal	80000bce <acquire>
  while(i < n){
    80004650:	0b405a63          	blez	s4,80004704 <pipewrite+0xd8>
    80004654:	f05a                	sd	s6,32(sp)
    80004656:	ec5e                	sd	s7,24(sp)
    80004658:	e862                	sd	s8,16(sp)
  int i = 0;
    8000465a:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    8000465c:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    8000465e:	21848c13          	addi	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80004662:	21c48b93          	addi	s7,s1,540
    80004666:	a81d                	j	8000469c <pipewrite+0x70>
      release(&pi->lock);
    80004668:	8526                	mv	a0,s1
    8000466a:	dfcfc0ef          	jal	80000c66 <release>
      return -1;
    8000466e:	597d                	li	s2,-1
    80004670:	7b02                	ld	s6,32(sp)
    80004672:	6be2                	ld	s7,24(sp)
    80004674:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004676:	854a                	mv	a0,s2
    80004678:	60e6                	ld	ra,88(sp)
    8000467a:	6446                	ld	s0,80(sp)
    8000467c:	64a6                	ld	s1,72(sp)
    8000467e:	6906                	ld	s2,64(sp)
    80004680:	79e2                	ld	s3,56(sp)
    80004682:	7a42                	ld	s4,48(sp)
    80004684:	7aa2                	ld	s5,40(sp)
    80004686:	6125                	addi	sp,sp,96
    80004688:	8082                	ret
      wakeup(&pi->nread);
    8000468a:	8562                	mv	a0,s8
    8000468c:	9fbfd0ef          	jal	80002086 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80004690:	85a6                	mv	a1,s1
    80004692:	855e                	mv	a0,s7
    80004694:	9a7fd0ef          	jal	8000203a <sleep>
  while(i < n){
    80004698:	05495b63          	bge	s2,s4,800046ee <pipewrite+0xc2>
    if(pi->readopen == 0 || killed(pr)){
    8000469c:	2204a783          	lw	a5,544(s1)
    800046a0:	d7e1                	beqz	a5,80004668 <pipewrite+0x3c>
    800046a2:	854e                	mv	a0,s3
    800046a4:	bcffd0ef          	jal	80002272 <killed>
    800046a8:	f161                	bnez	a0,80004668 <pipewrite+0x3c>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    800046aa:	2184a783          	lw	a5,536(s1)
    800046ae:	21c4a703          	lw	a4,540(s1)
    800046b2:	2007879b          	addiw	a5,a5,512
    800046b6:	fcf70ae3          	beq	a4,a5,8000468a <pipewrite+0x5e>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    800046ba:	4685                	li	a3,1
    800046bc:	01590633          	add	a2,s2,s5
    800046c0:	faf40593          	addi	a1,s0,-81
    800046c4:	0509b503          	ld	a0,80(s3)
    800046c8:	ffffc0ef          	jal	800016c6 <copyin>
    800046cc:	03650e63          	beq	a0,s6,80004708 <pipewrite+0xdc>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    800046d0:	21c4a783          	lw	a5,540(s1)
    800046d4:	0017871b          	addiw	a4,a5,1
    800046d8:	20e4ae23          	sw	a4,540(s1)
    800046dc:	1ff7f793          	andi	a5,a5,511
    800046e0:	97a6                	add	a5,a5,s1
    800046e2:	faf44703          	lbu	a4,-81(s0)
    800046e6:	00e78c23          	sb	a4,24(a5)
      i++;
    800046ea:	2905                	addiw	s2,s2,1
    800046ec:	b775                	j	80004698 <pipewrite+0x6c>
    800046ee:	7b02                	ld	s6,32(sp)
    800046f0:	6be2                	ld	s7,24(sp)
    800046f2:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    800046f4:	21848513          	addi	a0,s1,536
    800046f8:	98ffd0ef          	jal	80002086 <wakeup>
  release(&pi->lock);
    800046fc:	8526                	mv	a0,s1
    800046fe:	d68fc0ef          	jal	80000c66 <release>
  return i;
    80004702:	bf95                	j	80004676 <pipewrite+0x4a>
  int i = 0;
    80004704:	4901                	li	s2,0
    80004706:	b7fd                	j	800046f4 <pipewrite+0xc8>
    80004708:	7b02                	ld	s6,32(sp)
    8000470a:	6be2                	ld	s7,24(sp)
    8000470c:	6c42                	ld	s8,16(sp)
    8000470e:	b7dd                	j	800046f4 <pipewrite+0xc8>

0000000080004710 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004710:	715d                	addi	sp,sp,-80
    80004712:	e486                	sd	ra,72(sp)
    80004714:	e0a2                	sd	s0,64(sp)
    80004716:	fc26                	sd	s1,56(sp)
    80004718:	f84a                	sd	s2,48(sp)
    8000471a:	f44e                	sd	s3,40(sp)
    8000471c:	f052                	sd	s4,32(sp)
    8000471e:	ec56                	sd	s5,24(sp)
    80004720:	0880                	addi	s0,sp,80
    80004722:	84aa                	mv	s1,a0
    80004724:	892e                	mv	s2,a1
    80004726:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004728:	9a6fd0ef          	jal	800018ce <myproc>
    8000472c:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    8000472e:	8526                	mv	a0,s1
    80004730:	c9efc0ef          	jal	80000bce <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004734:	2184a703          	lw	a4,536(s1)
    80004738:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    8000473c:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004740:	02f71563          	bne	a4,a5,8000476a <piperead+0x5a>
    80004744:	2244a783          	lw	a5,548(s1)
    80004748:	cb85                	beqz	a5,80004778 <piperead+0x68>
    if(killed(pr)){
    8000474a:	8552                	mv	a0,s4
    8000474c:	b27fd0ef          	jal	80002272 <killed>
    80004750:	ed19                	bnez	a0,8000476e <piperead+0x5e>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004752:	85a6                	mv	a1,s1
    80004754:	854e                	mv	a0,s3
    80004756:	8e5fd0ef          	jal	8000203a <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    8000475a:	2184a703          	lw	a4,536(s1)
    8000475e:	21c4a783          	lw	a5,540(s1)
    80004762:	fef701e3          	beq	a4,a5,80004744 <piperead+0x34>
    80004766:	e85a                	sd	s6,16(sp)
    80004768:	a809                	j	8000477a <piperead+0x6a>
    8000476a:	e85a                	sd	s6,16(sp)
    8000476c:	a039                	j	8000477a <piperead+0x6a>
      release(&pi->lock);
    8000476e:	8526                	mv	a0,s1
    80004770:	cf6fc0ef          	jal	80000c66 <release>
      return -1;
    80004774:	59fd                	li	s3,-1
    80004776:	a8b1                	j	800047d2 <piperead+0xc2>
    80004778:	e85a                	sd	s6,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000477a:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    8000477c:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000477e:	05505263          	blez	s5,800047c2 <piperead+0xb2>
    if(pi->nread == pi->nwrite)
    80004782:	2184a783          	lw	a5,536(s1)
    80004786:	21c4a703          	lw	a4,540(s1)
    8000478a:	02f70c63          	beq	a4,a5,800047c2 <piperead+0xb2>
    ch = pi->data[pi->nread++ % PIPESIZE];
    8000478e:	0017871b          	addiw	a4,a5,1
    80004792:	20e4ac23          	sw	a4,536(s1)
    80004796:	1ff7f793          	andi	a5,a5,511
    8000479a:	97a6                	add	a5,a5,s1
    8000479c:	0187c783          	lbu	a5,24(a5)
    800047a0:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    800047a4:	4685                	li	a3,1
    800047a6:	fbf40613          	addi	a2,s0,-65
    800047aa:	85ca                	mv	a1,s2
    800047ac:	050a3503          	ld	a0,80(s4)
    800047b0:	e33fc0ef          	jal	800015e2 <copyout>
    800047b4:	01650763          	beq	a0,s6,800047c2 <piperead+0xb2>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    800047b8:	2985                	addiw	s3,s3,1
    800047ba:	0905                	addi	s2,s2,1
    800047bc:	fd3a93e3          	bne	s5,s3,80004782 <piperead+0x72>
    800047c0:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    800047c2:	21c48513          	addi	a0,s1,540
    800047c6:	8c1fd0ef          	jal	80002086 <wakeup>
  release(&pi->lock);
    800047ca:	8526                	mv	a0,s1
    800047cc:	c9afc0ef          	jal	80000c66 <release>
    800047d0:	6b42                	ld	s6,16(sp)
  return i;
}
    800047d2:	854e                	mv	a0,s3
    800047d4:	60a6                	ld	ra,72(sp)
    800047d6:	6406                	ld	s0,64(sp)
    800047d8:	74e2                	ld	s1,56(sp)
    800047da:	7942                	ld	s2,48(sp)
    800047dc:	79a2                	ld	s3,40(sp)
    800047de:	7a02                	ld	s4,32(sp)
    800047e0:	6ae2                	ld	s5,24(sp)
    800047e2:	6161                	addi	sp,sp,80
    800047e4:	8082                	ret

00000000800047e6 <flags2perm>:

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    800047e6:	1141                	addi	sp,sp,-16
    800047e8:	e422                	sd	s0,8(sp)
    800047ea:	0800                	addi	s0,sp,16
    800047ec:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    800047ee:	8905                	andi	a0,a0,1
    800047f0:	050e                	slli	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    800047f2:	8b89                	andi	a5,a5,2
    800047f4:	c399                	beqz	a5,800047fa <flags2perm+0x14>
      perm |= PTE_W;
    800047f6:	00456513          	ori	a0,a0,4
    return perm;
}
    800047fa:	6422                	ld	s0,8(sp)
    800047fc:	0141                	addi	sp,sp,16
    800047fe:	8082                	ret

0000000080004800 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004800:	df010113          	addi	sp,sp,-528
    80004804:	20113423          	sd	ra,520(sp)
    80004808:	20813023          	sd	s0,512(sp)
    8000480c:	ffa6                	sd	s1,504(sp)
    8000480e:	fbca                	sd	s2,496(sp)
    80004810:	0c00                	addi	s0,sp,528
    80004812:	892a                	mv	s2,a0
    80004814:	dea43c23          	sd	a0,-520(s0)
    80004818:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    8000481c:	8b2fd0ef          	jal	800018ce <myproc>
    80004820:	84aa                	mv	s1,a0

  begin_op();
    80004822:	d9aff0ef          	jal	80003dbc <begin_op>

  // Open the executable file.
  if((ip = namei(path)) == 0){
    80004826:	854a                	mv	a0,s2
    80004828:	bc0ff0ef          	jal	80003be8 <namei>
    8000482c:	c931                	beqz	a0,80004880 <kexec+0x80>
    8000482e:	f3d2                	sd	s4,480(sp)
    80004830:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004832:	ba1fe0ef          	jal	800033d2 <ilock>

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004836:	04000713          	li	a4,64
    8000483a:	4681                	li	a3,0
    8000483c:	e5040613          	addi	a2,s0,-432
    80004840:	4581                	li	a1,0
    80004842:	8552                	mv	a0,s4
    80004844:	f1ffe0ef          	jal	80003762 <readi>
    80004848:	04000793          	li	a5,64
    8000484c:	00f51a63          	bne	a0,a5,80004860 <kexec+0x60>
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    80004850:	e5042703          	lw	a4,-432(s0)
    80004854:	464c47b7          	lui	a5,0x464c4
    80004858:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    8000485c:	02f70663          	beq	a4,a5,80004888 <kexec+0x88>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80004860:	8552                	mv	a0,s4
    80004862:	d7bfe0ef          	jal	800035dc <iunlockput>
    end_op();
    80004866:	dc0ff0ef          	jal	80003e26 <end_op>
  }
  return -1;
    8000486a:	557d                	li	a0,-1
    8000486c:	7a1e                	ld	s4,480(sp)
}
    8000486e:	20813083          	ld	ra,520(sp)
    80004872:	20013403          	ld	s0,512(sp)
    80004876:	74fe                	ld	s1,504(sp)
    80004878:	795e                	ld	s2,496(sp)
    8000487a:	21010113          	addi	sp,sp,528
    8000487e:	8082                	ret
    end_op();
    80004880:	da6ff0ef          	jal	80003e26 <end_op>
    return -1;
    80004884:	557d                	li	a0,-1
    80004886:	b7e5                	j	8000486e <kexec+0x6e>
    80004888:	ebda                	sd	s6,464(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    8000488a:	8526                	mv	a0,s1
    8000488c:	a00fd0ef          	jal	80001a8c <proc_pagetable>
    80004890:	8b2a                	mv	s6,a0
    80004892:	2c050b63          	beqz	a0,80004b68 <kexec+0x368>
    80004896:	f7ce                	sd	s3,488(sp)
    80004898:	efd6                	sd	s5,472(sp)
    8000489a:	e7de                	sd	s7,456(sp)
    8000489c:	e3e2                	sd	s8,448(sp)
    8000489e:	ff66                	sd	s9,440(sp)
    800048a0:	fb6a                	sd	s10,432(sp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800048a2:	e7042d03          	lw	s10,-400(s0)
    800048a6:	e8845783          	lhu	a5,-376(s0)
    800048aa:	12078963          	beqz	a5,800049dc <kexec+0x1dc>
    800048ae:	f76e                	sd	s11,424(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800048b0:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800048b2:	4d81                	li	s11,0
    if(ph.vaddr % PGSIZE != 0)
    800048b4:	6c85                	lui	s9,0x1
    800048b6:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    800048ba:	def43823          	sd	a5,-528(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    800048be:	6a85                	lui	s5,0x1
    800048c0:	a085                	j	80004920 <kexec+0x120>
      panic("loadseg: address should exist");
    800048c2:	00003517          	auipc	a0,0x3
    800048c6:	d1e50513          	addi	a0,a0,-738 # 800075e0 <etext+0x5e0>
    800048ca:	f17fb0ef          	jal	800007e0 <panic>
    if(sz - i < PGSIZE)
    800048ce:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    800048d0:	8726                	mv	a4,s1
    800048d2:	012c06bb          	addw	a3,s8,s2
    800048d6:	4581                	li	a1,0
    800048d8:	8552                	mv	a0,s4
    800048da:	e89fe0ef          	jal	80003762 <readi>
    800048de:	2501                	sext.w	a0,a0
    800048e0:	24a49a63          	bne	s1,a0,80004b34 <kexec+0x334>
  for(i = 0; i < sz; i += PGSIZE){
    800048e4:	012a893b          	addw	s2,s5,s2
    800048e8:	03397363          	bgeu	s2,s3,8000490e <kexec+0x10e>
    pa = walkaddr(pagetable, va + i);
    800048ec:	02091593          	slli	a1,s2,0x20
    800048f0:	9181                	srli	a1,a1,0x20
    800048f2:	95de                	add	a1,a1,s7
    800048f4:	855a                	mv	a0,s6
    800048f6:	ebafc0ef          	jal	80000fb0 <walkaddr>
    800048fa:	862a                	mv	a2,a0
    if(pa == 0)
    800048fc:	d179                	beqz	a0,800048c2 <kexec+0xc2>
    if(sz - i < PGSIZE)
    800048fe:	412984bb          	subw	s1,s3,s2
    80004902:	0004879b          	sext.w	a5,s1
    80004906:	fcfcf4e3          	bgeu	s9,a5,800048ce <kexec+0xce>
    8000490a:	84d6                	mv	s1,s5
    8000490c:	b7c9                	j	800048ce <kexec+0xce>
    sz = sz1;
    8000490e:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004912:	2d85                	addiw	s11,s11,1
    80004914:	038d0d1b          	addiw	s10,s10,56 # 1038 <_entry-0x7fffefc8>
    80004918:	e8845783          	lhu	a5,-376(s0)
    8000491c:	08fdd063          	bge	s11,a5,8000499c <kexec+0x19c>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004920:	2d01                	sext.w	s10,s10
    80004922:	03800713          	li	a4,56
    80004926:	86ea                	mv	a3,s10
    80004928:	e1840613          	addi	a2,s0,-488
    8000492c:	4581                	li	a1,0
    8000492e:	8552                	mv	a0,s4
    80004930:	e33fe0ef          	jal	80003762 <readi>
    80004934:	03800793          	li	a5,56
    80004938:	1cf51663          	bne	a0,a5,80004b04 <kexec+0x304>
    if(ph.type != ELF_PROG_LOAD)
    8000493c:	e1842783          	lw	a5,-488(s0)
    80004940:	4705                	li	a4,1
    80004942:	fce798e3          	bne	a5,a4,80004912 <kexec+0x112>
    if(ph.memsz < ph.filesz)
    80004946:	e4043483          	ld	s1,-448(s0)
    8000494a:	e3843783          	ld	a5,-456(s0)
    8000494e:	1af4ef63          	bltu	s1,a5,80004b0c <kexec+0x30c>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80004952:	e2843783          	ld	a5,-472(s0)
    80004956:	94be                	add	s1,s1,a5
    80004958:	1af4ee63          	bltu	s1,a5,80004b14 <kexec+0x314>
    if(ph.vaddr % PGSIZE != 0)
    8000495c:	df043703          	ld	a4,-528(s0)
    80004960:	8ff9                	and	a5,a5,a4
    80004962:	1a079d63          	bnez	a5,80004b1c <kexec+0x31c>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80004966:	e1c42503          	lw	a0,-484(s0)
    8000496a:	e7dff0ef          	jal	800047e6 <flags2perm>
    8000496e:	86aa                	mv	a3,a0
    80004970:	8626                	mv	a2,s1
    80004972:	85ca                	mv	a1,s2
    80004974:	855a                	mv	a0,s6
    80004976:	913fc0ef          	jal	80001288 <uvmalloc>
    8000497a:	e0a43423          	sd	a0,-504(s0)
    8000497e:	1a050363          	beqz	a0,80004b24 <kexec+0x324>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004982:	e2843b83          	ld	s7,-472(s0)
    80004986:	e2042c03          	lw	s8,-480(s0)
    8000498a:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    8000498e:	00098463          	beqz	s3,80004996 <kexec+0x196>
    80004992:	4901                	li	s2,0
    80004994:	bfa1                	j	800048ec <kexec+0xec>
    sz = sz1;
    80004996:	e0843903          	ld	s2,-504(s0)
    8000499a:	bfa5                	j	80004912 <kexec+0x112>
    8000499c:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    8000499e:	8552                	mv	a0,s4
    800049a0:	c3dfe0ef          	jal	800035dc <iunlockput>
  end_op();
    800049a4:	c82ff0ef          	jal	80003e26 <end_op>
  p = myproc();
    800049a8:	f27fc0ef          	jal	800018ce <myproc>
    800049ac:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    800049ae:	04853c83          	ld	s9,72(a0)
  sz = PGROUNDUP(sz);
    800049b2:	6985                	lui	s3,0x1
    800049b4:	19fd                	addi	s3,s3,-1 # fff <_entry-0x7ffff001>
    800049b6:	99ca                	add	s3,s3,s2
    800049b8:	77fd                	lui	a5,0xfffff
    800049ba:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    800049be:	4691                	li	a3,4
    800049c0:	6609                	lui	a2,0x2
    800049c2:	964e                	add	a2,a2,s3
    800049c4:	85ce                	mv	a1,s3
    800049c6:	855a                	mv	a0,s6
    800049c8:	8c1fc0ef          	jal	80001288 <uvmalloc>
    800049cc:	892a                	mv	s2,a0
    800049ce:	e0a43423          	sd	a0,-504(s0)
    800049d2:	e519                	bnez	a0,800049e0 <kexec+0x1e0>
  if(pagetable)
    800049d4:	e1343423          	sd	s3,-504(s0)
    800049d8:	4a01                	li	s4,0
    800049da:	aab1                	j	80004b36 <kexec+0x336>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800049dc:	4901                	li	s2,0
    800049de:	b7c1                	j	8000499e <kexec+0x19e>
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
    800049e0:	75f9                	lui	a1,0xffffe
    800049e2:	95aa                	add	a1,a1,a0
    800049e4:	855a                	mv	a0,s6
    800049e6:	a79fc0ef          	jal	8000145e <uvmclear>
  stackbase = sp - USERSTACK*PGSIZE;
    800049ea:	7bfd                	lui	s7,0xfffff
    800049ec:	9bca                	add	s7,s7,s2
  for(argc = 0; argv[argc]; argc++) {
    800049ee:	e0043783          	ld	a5,-512(s0)
    800049f2:	6388                	ld	a0,0(a5)
    800049f4:	cd39                	beqz	a0,80004a52 <kexec+0x252>
    800049f6:	e9040993          	addi	s3,s0,-368
    800049fa:	f9040c13          	addi	s8,s0,-112
    800049fe:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    80004a00:	c12fc0ef          	jal	80000e12 <strlen>
    80004a04:	0015079b          	addiw	a5,a0,1
    80004a08:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004a0c:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    80004a10:	11796e63          	bltu	s2,s7,80004b2c <kexec+0x32c>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004a14:	e0043d03          	ld	s10,-512(s0)
    80004a18:	000d3a03          	ld	s4,0(s10)
    80004a1c:	8552                	mv	a0,s4
    80004a1e:	bf4fc0ef          	jal	80000e12 <strlen>
    80004a22:	0015069b          	addiw	a3,a0,1
    80004a26:	8652                	mv	a2,s4
    80004a28:	85ca                	mv	a1,s2
    80004a2a:	855a                	mv	a0,s6
    80004a2c:	bb7fc0ef          	jal	800015e2 <copyout>
    80004a30:	10054063          	bltz	a0,80004b30 <kexec+0x330>
    ustack[argc] = sp;
    80004a34:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80004a38:	0485                	addi	s1,s1,1
    80004a3a:	008d0793          	addi	a5,s10,8
    80004a3e:	e0f43023          	sd	a5,-512(s0)
    80004a42:	008d3503          	ld	a0,8(s10)
    80004a46:	c909                	beqz	a0,80004a58 <kexec+0x258>
    if(argc >= MAXARG)
    80004a48:	09a1                	addi	s3,s3,8
    80004a4a:	fb899be3          	bne	s3,s8,80004a00 <kexec+0x200>
  ip = 0;
    80004a4e:	4a01                	li	s4,0
    80004a50:	a0dd                	j	80004b36 <kexec+0x336>
  sp = sz;
    80004a52:	e0843903          	ld	s2,-504(s0)
  for(argc = 0; argv[argc]; argc++) {
    80004a56:	4481                	li	s1,0
  ustack[argc] = 0;
    80004a58:	00349793          	slli	a5,s1,0x3
    80004a5c:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffdafb8>
    80004a60:	97a2                	add	a5,a5,s0
    80004a62:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80004a66:	00148693          	addi	a3,s1,1
    80004a6a:	068e                	slli	a3,a3,0x3
    80004a6c:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80004a70:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    80004a74:	e0843983          	ld	s3,-504(s0)
  if(sp < stackbase)
    80004a78:	f5796ee3          	bltu	s2,s7,800049d4 <kexec+0x1d4>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80004a7c:	e9040613          	addi	a2,s0,-368
    80004a80:	85ca                	mv	a1,s2
    80004a82:	855a                	mv	a0,s6
    80004a84:	b5ffc0ef          	jal	800015e2 <copyout>
    80004a88:	0e054263          	bltz	a0,80004b6c <kexec+0x36c>
  p->trapframe->a1 = sp;
    80004a8c:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    80004a90:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    80004a94:	df843783          	ld	a5,-520(s0)
    80004a98:	0007c703          	lbu	a4,0(a5)
    80004a9c:	cf11                	beqz	a4,80004ab8 <kexec+0x2b8>
    80004a9e:	0785                	addi	a5,a5,1
    if(*s == '/')
    80004aa0:	02f00693          	li	a3,47
    80004aa4:	a039                	j	80004ab2 <kexec+0x2b2>
      last = s+1;
    80004aa6:	def43c23          	sd	a5,-520(s0)
  for(last=s=path; *s; s++)
    80004aaa:	0785                	addi	a5,a5,1
    80004aac:	fff7c703          	lbu	a4,-1(a5)
    80004ab0:	c701                	beqz	a4,80004ab8 <kexec+0x2b8>
    if(*s == '/')
    80004ab2:	fed71ce3          	bne	a4,a3,80004aaa <kexec+0x2aa>
    80004ab6:	bfc5                	j	80004aa6 <kexec+0x2a6>
  safestrcpy(p->name, last, sizeof(p->name));
    80004ab8:	4641                	li	a2,16
    80004aba:	df843583          	ld	a1,-520(s0)
    80004abe:	158a8513          	addi	a0,s5,344
    80004ac2:	b1efc0ef          	jal	80000de0 <safestrcpy>
  oldpagetable = p->pagetable;
    80004ac6:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    80004aca:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    80004ace:	e0843783          	ld	a5,-504(s0)
    80004ad2:	04fab423          	sd	a5,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    80004ad6:	058ab783          	ld	a5,88(s5)
    80004ada:	e6843703          	ld	a4,-408(s0)
    80004ade:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80004ae0:	058ab783          	ld	a5,88(s5)
    80004ae4:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004ae8:	85e6                	mv	a1,s9
    80004aea:	826fd0ef          	jal	80001b10 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004aee:	0004851b          	sext.w	a0,s1
    80004af2:	79be                	ld	s3,488(sp)
    80004af4:	7a1e                	ld	s4,480(sp)
    80004af6:	6afe                	ld	s5,472(sp)
    80004af8:	6b5e                	ld	s6,464(sp)
    80004afa:	6bbe                	ld	s7,456(sp)
    80004afc:	6c1e                	ld	s8,448(sp)
    80004afe:	7cfa                	ld	s9,440(sp)
    80004b00:	7d5a                	ld	s10,432(sp)
    80004b02:	b3b5                	j	8000486e <kexec+0x6e>
    80004b04:	e1243423          	sd	s2,-504(s0)
    80004b08:	7dba                	ld	s11,424(sp)
    80004b0a:	a035                	j	80004b36 <kexec+0x336>
    80004b0c:	e1243423          	sd	s2,-504(s0)
    80004b10:	7dba                	ld	s11,424(sp)
    80004b12:	a015                	j	80004b36 <kexec+0x336>
    80004b14:	e1243423          	sd	s2,-504(s0)
    80004b18:	7dba                	ld	s11,424(sp)
    80004b1a:	a831                	j	80004b36 <kexec+0x336>
    80004b1c:	e1243423          	sd	s2,-504(s0)
    80004b20:	7dba                	ld	s11,424(sp)
    80004b22:	a811                	j	80004b36 <kexec+0x336>
    80004b24:	e1243423          	sd	s2,-504(s0)
    80004b28:	7dba                	ld	s11,424(sp)
    80004b2a:	a031                	j	80004b36 <kexec+0x336>
  ip = 0;
    80004b2c:	4a01                	li	s4,0
    80004b2e:	a021                	j	80004b36 <kexec+0x336>
    80004b30:	4a01                	li	s4,0
  if(pagetable)
    80004b32:	a011                	j	80004b36 <kexec+0x336>
    80004b34:	7dba                	ld	s11,424(sp)
    proc_freepagetable(pagetable, sz);
    80004b36:	e0843583          	ld	a1,-504(s0)
    80004b3a:	855a                	mv	a0,s6
    80004b3c:	fd5fc0ef          	jal	80001b10 <proc_freepagetable>
  return -1;
    80004b40:	557d                	li	a0,-1
  if(ip){
    80004b42:	000a1b63          	bnez	s4,80004b58 <kexec+0x358>
    80004b46:	79be                	ld	s3,488(sp)
    80004b48:	7a1e                	ld	s4,480(sp)
    80004b4a:	6afe                	ld	s5,472(sp)
    80004b4c:	6b5e                	ld	s6,464(sp)
    80004b4e:	6bbe                	ld	s7,456(sp)
    80004b50:	6c1e                	ld	s8,448(sp)
    80004b52:	7cfa                	ld	s9,440(sp)
    80004b54:	7d5a                	ld	s10,432(sp)
    80004b56:	bb21                	j	8000486e <kexec+0x6e>
    80004b58:	79be                	ld	s3,488(sp)
    80004b5a:	6afe                	ld	s5,472(sp)
    80004b5c:	6b5e                	ld	s6,464(sp)
    80004b5e:	6bbe                	ld	s7,456(sp)
    80004b60:	6c1e                	ld	s8,448(sp)
    80004b62:	7cfa                	ld	s9,440(sp)
    80004b64:	7d5a                	ld	s10,432(sp)
    80004b66:	b9ed                	j	80004860 <kexec+0x60>
    80004b68:	6b5e                	ld	s6,464(sp)
    80004b6a:	b9dd                	j	80004860 <kexec+0x60>
  sz = sz1;
    80004b6c:	e0843983          	ld	s3,-504(s0)
    80004b70:	b595                	j	800049d4 <kexec+0x1d4>

0000000080004b72 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004b72:	7179                	addi	sp,sp,-48
    80004b74:	f406                	sd	ra,40(sp)
    80004b76:	f022                	sd	s0,32(sp)
    80004b78:	ec26                	sd	s1,24(sp)
    80004b7a:	e84a                	sd	s2,16(sp)
    80004b7c:	1800                	addi	s0,sp,48
    80004b7e:	892e                	mv	s2,a1
    80004b80:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004b82:	fdc40593          	addi	a1,s0,-36
    80004b86:	dc7fd0ef          	jal	8000294c <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80004b8a:	fdc42703          	lw	a4,-36(s0)
    80004b8e:	47bd                	li	a5,15
    80004b90:	02e7e963          	bltu	a5,a4,80004bc2 <argfd+0x50>
    80004b94:	d3bfc0ef          	jal	800018ce <myproc>
    80004b98:	fdc42703          	lw	a4,-36(s0)
    80004b9c:	01a70793          	addi	a5,a4,26
    80004ba0:	078e                	slli	a5,a5,0x3
    80004ba2:	953e                	add	a0,a0,a5
    80004ba4:	611c                	ld	a5,0(a0)
    80004ba6:	c385                	beqz	a5,80004bc6 <argfd+0x54>
    return -1;
  if(pfd)
    80004ba8:	00090463          	beqz	s2,80004bb0 <argfd+0x3e>
    *pfd = fd;
    80004bac:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80004bb0:	4501                	li	a0,0
  if(pf)
    80004bb2:	c091                	beqz	s1,80004bb6 <argfd+0x44>
    *pf = f;
    80004bb4:	e09c                	sd	a5,0(s1)
}
    80004bb6:	70a2                	ld	ra,40(sp)
    80004bb8:	7402                	ld	s0,32(sp)
    80004bba:	64e2                	ld	s1,24(sp)
    80004bbc:	6942                	ld	s2,16(sp)
    80004bbe:	6145                	addi	sp,sp,48
    80004bc0:	8082                	ret
    return -1;
    80004bc2:	557d                	li	a0,-1
    80004bc4:	bfcd                	j	80004bb6 <argfd+0x44>
    80004bc6:	557d                	li	a0,-1
    80004bc8:	b7fd                	j	80004bb6 <argfd+0x44>

0000000080004bca <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004bca:	1101                	addi	sp,sp,-32
    80004bcc:	ec06                	sd	ra,24(sp)
    80004bce:	e822                	sd	s0,16(sp)
    80004bd0:	e426                	sd	s1,8(sp)
    80004bd2:	1000                	addi	s0,sp,32
    80004bd4:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004bd6:	cf9fc0ef          	jal	800018ce <myproc>
    80004bda:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80004bdc:	0d050793          	addi	a5,a0,208
    80004be0:	4501                	li	a0,0
    80004be2:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80004be4:	6398                	ld	a4,0(a5)
    80004be6:	cb19                	beqz	a4,80004bfc <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80004be8:	2505                	addiw	a0,a0,1
    80004bea:	07a1                	addi	a5,a5,8
    80004bec:	fed51ce3          	bne	a0,a3,80004be4 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004bf0:	557d                	li	a0,-1
}
    80004bf2:	60e2                	ld	ra,24(sp)
    80004bf4:	6442                	ld	s0,16(sp)
    80004bf6:	64a2                	ld	s1,8(sp)
    80004bf8:	6105                	addi	sp,sp,32
    80004bfa:	8082                	ret
      p->ofile[fd] = f;
    80004bfc:	01a50793          	addi	a5,a0,26
    80004c00:	078e                	slli	a5,a5,0x3
    80004c02:	963e                	add	a2,a2,a5
    80004c04:	e204                	sd	s1,0(a2)
      return fd;
    80004c06:	b7f5                	j	80004bf2 <fdalloc+0x28>

0000000080004c08 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80004c08:	715d                	addi	sp,sp,-80
    80004c0a:	e486                	sd	ra,72(sp)
    80004c0c:	e0a2                	sd	s0,64(sp)
    80004c0e:	fc26                	sd	s1,56(sp)
    80004c10:	f84a                	sd	s2,48(sp)
    80004c12:	f44e                	sd	s3,40(sp)
    80004c14:	ec56                	sd	s5,24(sp)
    80004c16:	e85a                	sd	s6,16(sp)
    80004c18:	0880                	addi	s0,sp,80
    80004c1a:	8b2e                	mv	s6,a1
    80004c1c:	89b2                	mv	s3,a2
    80004c1e:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80004c20:	fb040593          	addi	a1,s0,-80
    80004c24:	fdffe0ef          	jal	80003c02 <nameiparent>
    80004c28:	84aa                	mv	s1,a0
    80004c2a:	10050a63          	beqz	a0,80004d3e <create+0x136>
    return 0;

  ilock(dp);
    80004c2e:	fa4fe0ef          	jal	800033d2 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80004c32:	4601                	li	a2,0
    80004c34:	fb040593          	addi	a1,s0,-80
    80004c38:	8526                	mv	a0,s1
    80004c3a:	d49fe0ef          	jal	80003982 <dirlookup>
    80004c3e:	8aaa                	mv	s5,a0
    80004c40:	c129                	beqz	a0,80004c82 <create+0x7a>
    iunlockput(dp);
    80004c42:	8526                	mv	a0,s1
    80004c44:	999fe0ef          	jal	800035dc <iunlockput>
    ilock(ip);
    80004c48:	8556                	mv	a0,s5
    80004c4a:	f88fe0ef          	jal	800033d2 <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004c4e:	4789                	li	a5,2
    80004c50:	02fb1463          	bne	s6,a5,80004c78 <create+0x70>
    80004c54:	044ad783          	lhu	a5,68(s5)
    80004c58:	37f9                	addiw	a5,a5,-2
    80004c5a:	17c2                	slli	a5,a5,0x30
    80004c5c:	93c1                	srli	a5,a5,0x30
    80004c5e:	4705                	li	a4,1
    80004c60:	00f76c63          	bltu	a4,a5,80004c78 <create+0x70>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004c64:	8556                	mv	a0,s5
    80004c66:	60a6                	ld	ra,72(sp)
    80004c68:	6406                	ld	s0,64(sp)
    80004c6a:	74e2                	ld	s1,56(sp)
    80004c6c:	7942                	ld	s2,48(sp)
    80004c6e:	79a2                	ld	s3,40(sp)
    80004c70:	6ae2                	ld	s5,24(sp)
    80004c72:	6b42                	ld	s6,16(sp)
    80004c74:	6161                	addi	sp,sp,80
    80004c76:	8082                	ret
    iunlockput(ip);
    80004c78:	8556                	mv	a0,s5
    80004c7a:	963fe0ef          	jal	800035dc <iunlockput>
    return 0;
    80004c7e:	4a81                	li	s5,0
    80004c80:	b7d5                	j	80004c64 <create+0x5c>
    80004c82:	f052                	sd	s4,32(sp)
  if((ip = ialloc(dp->dev, type)) == 0){
    80004c84:	85da                	mv	a1,s6
    80004c86:	4088                	lw	a0,0(s1)
    80004c88:	ddafe0ef          	jal	80003262 <ialloc>
    80004c8c:	8a2a                	mv	s4,a0
    80004c8e:	cd15                	beqz	a0,80004cca <create+0xc2>
  ilock(ip);
    80004c90:	f42fe0ef          	jal	800033d2 <ilock>
  ip->major = major;
    80004c94:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    80004c98:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    80004c9c:	4905                	li	s2,1
    80004c9e:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    80004ca2:	8552                	mv	a0,s4
    80004ca4:	e7afe0ef          	jal	8000331e <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80004ca8:	032b0763          	beq	s6,s2,80004cd6 <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    80004cac:	004a2603          	lw	a2,4(s4)
    80004cb0:	fb040593          	addi	a1,s0,-80
    80004cb4:	8526                	mv	a0,s1
    80004cb6:	e99fe0ef          	jal	80003b4e <dirlink>
    80004cba:	06054563          	bltz	a0,80004d24 <create+0x11c>
  iunlockput(dp);
    80004cbe:	8526                	mv	a0,s1
    80004cc0:	91dfe0ef          	jal	800035dc <iunlockput>
  return ip;
    80004cc4:	8ad2                	mv	s5,s4
    80004cc6:	7a02                	ld	s4,32(sp)
    80004cc8:	bf71                	j	80004c64 <create+0x5c>
    iunlockput(dp);
    80004cca:	8526                	mv	a0,s1
    80004ccc:	911fe0ef          	jal	800035dc <iunlockput>
    return 0;
    80004cd0:	8ad2                	mv	s5,s4
    80004cd2:	7a02                	ld	s4,32(sp)
    80004cd4:	bf41                	j	80004c64 <create+0x5c>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004cd6:	004a2603          	lw	a2,4(s4)
    80004cda:	00003597          	auipc	a1,0x3
    80004cde:	92658593          	addi	a1,a1,-1754 # 80007600 <etext+0x600>
    80004ce2:	8552                	mv	a0,s4
    80004ce4:	e6bfe0ef          	jal	80003b4e <dirlink>
    80004ce8:	02054e63          	bltz	a0,80004d24 <create+0x11c>
    80004cec:	40d0                	lw	a2,4(s1)
    80004cee:	00003597          	auipc	a1,0x3
    80004cf2:	91a58593          	addi	a1,a1,-1766 # 80007608 <etext+0x608>
    80004cf6:	8552                	mv	a0,s4
    80004cf8:	e57fe0ef          	jal	80003b4e <dirlink>
    80004cfc:	02054463          	bltz	a0,80004d24 <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    80004d00:	004a2603          	lw	a2,4(s4)
    80004d04:	fb040593          	addi	a1,s0,-80
    80004d08:	8526                	mv	a0,s1
    80004d0a:	e45fe0ef          	jal	80003b4e <dirlink>
    80004d0e:	00054b63          	bltz	a0,80004d24 <create+0x11c>
    dp->nlink++;  // for ".."
    80004d12:	04a4d783          	lhu	a5,74(s1)
    80004d16:	2785                	addiw	a5,a5,1
    80004d18:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004d1c:	8526                	mv	a0,s1
    80004d1e:	e00fe0ef          	jal	8000331e <iupdate>
    80004d22:	bf71                	j	80004cbe <create+0xb6>
  ip->nlink = 0;
    80004d24:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    80004d28:	8552                	mv	a0,s4
    80004d2a:	df4fe0ef          	jal	8000331e <iupdate>
  iunlockput(ip);
    80004d2e:	8552                	mv	a0,s4
    80004d30:	8adfe0ef          	jal	800035dc <iunlockput>
  iunlockput(dp);
    80004d34:	8526                	mv	a0,s1
    80004d36:	8a7fe0ef          	jal	800035dc <iunlockput>
  return 0;
    80004d3a:	7a02                	ld	s4,32(sp)
    80004d3c:	b725                	j	80004c64 <create+0x5c>
    return 0;
    80004d3e:	8aaa                	mv	s5,a0
    80004d40:	b715                	j	80004c64 <create+0x5c>

0000000080004d42 <sys_dup>:
{
    80004d42:	7179                	addi	sp,sp,-48
    80004d44:	f406                	sd	ra,40(sp)
    80004d46:	f022                	sd	s0,32(sp)
    80004d48:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80004d4a:	fd840613          	addi	a2,s0,-40
    80004d4e:	4581                	li	a1,0
    80004d50:	4501                	li	a0,0
    80004d52:	e21ff0ef          	jal	80004b72 <argfd>
    return -1;
    80004d56:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80004d58:	02054363          	bltz	a0,80004d7e <sys_dup+0x3c>
    80004d5c:	ec26                	sd	s1,24(sp)
    80004d5e:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80004d60:	fd843903          	ld	s2,-40(s0)
    80004d64:	854a                	mv	a0,s2
    80004d66:	e65ff0ef          	jal	80004bca <fdalloc>
    80004d6a:	84aa                	mv	s1,a0
    return -1;
    80004d6c:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80004d6e:	00054d63          	bltz	a0,80004d88 <sys_dup+0x46>
  filedup(f);
    80004d72:	854a                	mv	a0,s2
    80004d74:	c2cff0ef          	jal	800041a0 <filedup>
  return fd;
    80004d78:	87a6                	mv	a5,s1
    80004d7a:	64e2                	ld	s1,24(sp)
    80004d7c:	6942                	ld	s2,16(sp)
}
    80004d7e:	853e                	mv	a0,a5
    80004d80:	70a2                	ld	ra,40(sp)
    80004d82:	7402                	ld	s0,32(sp)
    80004d84:	6145                	addi	sp,sp,48
    80004d86:	8082                	ret
    80004d88:	64e2                	ld	s1,24(sp)
    80004d8a:	6942                	ld	s2,16(sp)
    80004d8c:	bfcd                	j	80004d7e <sys_dup+0x3c>

0000000080004d8e <sys_read>:
{
    80004d8e:	7179                	addi	sp,sp,-48
    80004d90:	f406                	sd	ra,40(sp)
    80004d92:	f022                	sd	s0,32(sp)
    80004d94:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004d96:	fd840593          	addi	a1,s0,-40
    80004d9a:	4505                	li	a0,1
    80004d9c:	bcdfd0ef          	jal	80002968 <argaddr>
  argint(2, &n);
    80004da0:	fe440593          	addi	a1,s0,-28
    80004da4:	4509                	li	a0,2
    80004da6:	ba7fd0ef          	jal	8000294c <argint>
  if(argfd(0, 0, &f) < 0)
    80004daa:	fe840613          	addi	a2,s0,-24
    80004dae:	4581                	li	a1,0
    80004db0:	4501                	li	a0,0
    80004db2:	dc1ff0ef          	jal	80004b72 <argfd>
    80004db6:	87aa                	mv	a5,a0
    return -1;
    80004db8:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004dba:	0007ca63          	bltz	a5,80004dce <sys_read+0x40>
  return fileread(f, p, n);
    80004dbe:	fe442603          	lw	a2,-28(s0)
    80004dc2:	fd843583          	ld	a1,-40(s0)
    80004dc6:	fe843503          	ld	a0,-24(s0)
    80004dca:	d3cff0ef          	jal	80004306 <fileread>
}
    80004dce:	70a2                	ld	ra,40(sp)
    80004dd0:	7402                	ld	s0,32(sp)
    80004dd2:	6145                	addi	sp,sp,48
    80004dd4:	8082                	ret

0000000080004dd6 <sys_write>:
{
    80004dd6:	7179                	addi	sp,sp,-48
    80004dd8:	f406                	sd	ra,40(sp)
    80004dda:	f022                	sd	s0,32(sp)
    80004ddc:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004dde:	fd840593          	addi	a1,s0,-40
    80004de2:	4505                	li	a0,1
    80004de4:	b85fd0ef          	jal	80002968 <argaddr>
  argint(2, &n);
    80004de8:	fe440593          	addi	a1,s0,-28
    80004dec:	4509                	li	a0,2
    80004dee:	b5ffd0ef          	jal	8000294c <argint>
  if(argfd(0, 0, &f) < 0)
    80004df2:	fe840613          	addi	a2,s0,-24
    80004df6:	4581                	li	a1,0
    80004df8:	4501                	li	a0,0
    80004dfa:	d79ff0ef          	jal	80004b72 <argfd>
    80004dfe:	87aa                	mv	a5,a0
    return -1;
    80004e00:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004e02:	0007ca63          	bltz	a5,80004e16 <sys_write+0x40>
  return filewrite(f, p, n);
    80004e06:	fe442603          	lw	a2,-28(s0)
    80004e0a:	fd843583          	ld	a1,-40(s0)
    80004e0e:	fe843503          	ld	a0,-24(s0)
    80004e12:	dceff0ef          	jal	800043e0 <filewrite>
}
    80004e16:	70a2                	ld	ra,40(sp)
    80004e18:	7402                	ld	s0,32(sp)
    80004e1a:	6145                	addi	sp,sp,48
    80004e1c:	8082                	ret

0000000080004e1e <sys_close>:
{
    80004e1e:	1101                	addi	sp,sp,-32
    80004e20:	ec06                	sd	ra,24(sp)
    80004e22:	e822                	sd	s0,16(sp)
    80004e24:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80004e26:	fe040613          	addi	a2,s0,-32
    80004e2a:	fec40593          	addi	a1,s0,-20
    80004e2e:	4501                	li	a0,0
    80004e30:	d43ff0ef          	jal	80004b72 <argfd>
    return -1;
    80004e34:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80004e36:	02054063          	bltz	a0,80004e56 <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80004e3a:	a95fc0ef          	jal	800018ce <myproc>
    80004e3e:	fec42783          	lw	a5,-20(s0)
    80004e42:	07e9                	addi	a5,a5,26
    80004e44:	078e                	slli	a5,a5,0x3
    80004e46:	953e                	add	a0,a0,a5
    80004e48:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004e4c:	fe043503          	ld	a0,-32(s0)
    80004e50:	b96ff0ef          	jal	800041e6 <fileclose>
  return 0;
    80004e54:	4781                	li	a5,0
}
    80004e56:	853e                	mv	a0,a5
    80004e58:	60e2                	ld	ra,24(sp)
    80004e5a:	6442                	ld	s0,16(sp)
    80004e5c:	6105                	addi	sp,sp,32
    80004e5e:	8082                	ret

0000000080004e60 <sys_fstat>:
{
    80004e60:	1101                	addi	sp,sp,-32
    80004e62:	ec06                	sd	ra,24(sp)
    80004e64:	e822                	sd	s0,16(sp)
    80004e66:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004e68:	fe040593          	addi	a1,s0,-32
    80004e6c:	4505                	li	a0,1
    80004e6e:	afbfd0ef          	jal	80002968 <argaddr>
  if(argfd(0, 0, &f) < 0)
    80004e72:	fe840613          	addi	a2,s0,-24
    80004e76:	4581                	li	a1,0
    80004e78:	4501                	li	a0,0
    80004e7a:	cf9ff0ef          	jal	80004b72 <argfd>
    80004e7e:	87aa                	mv	a5,a0
    return -1;
    80004e80:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004e82:	0007c863          	bltz	a5,80004e92 <sys_fstat+0x32>
  return filestat(f, st);
    80004e86:	fe043583          	ld	a1,-32(s0)
    80004e8a:	fe843503          	ld	a0,-24(s0)
    80004e8e:	c1aff0ef          	jal	800042a8 <filestat>
}
    80004e92:	60e2                	ld	ra,24(sp)
    80004e94:	6442                	ld	s0,16(sp)
    80004e96:	6105                	addi	sp,sp,32
    80004e98:	8082                	ret

0000000080004e9a <sys_link>:
{
    80004e9a:	7169                	addi	sp,sp,-304
    80004e9c:	f606                	sd	ra,296(sp)
    80004e9e:	f222                	sd	s0,288(sp)
    80004ea0:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004ea2:	08000613          	li	a2,128
    80004ea6:	ed040593          	addi	a1,s0,-304
    80004eaa:	4501                	li	a0,0
    80004eac:	ad9fd0ef          	jal	80002984 <argstr>
    return -1;
    80004eb0:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004eb2:	0c054e63          	bltz	a0,80004f8e <sys_link+0xf4>
    80004eb6:	08000613          	li	a2,128
    80004eba:	f5040593          	addi	a1,s0,-176
    80004ebe:	4505                	li	a0,1
    80004ec0:	ac5fd0ef          	jal	80002984 <argstr>
    return -1;
    80004ec4:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004ec6:	0c054463          	bltz	a0,80004f8e <sys_link+0xf4>
    80004eca:	ee26                	sd	s1,280(sp)
  begin_op();
    80004ecc:	ef1fe0ef          	jal	80003dbc <begin_op>
  if((ip = namei(old)) == 0){
    80004ed0:	ed040513          	addi	a0,s0,-304
    80004ed4:	d15fe0ef          	jal	80003be8 <namei>
    80004ed8:	84aa                	mv	s1,a0
    80004eda:	c53d                	beqz	a0,80004f48 <sys_link+0xae>
  ilock(ip);
    80004edc:	cf6fe0ef          	jal	800033d2 <ilock>
  if(ip->type == T_DIR){
    80004ee0:	04449703          	lh	a4,68(s1)
    80004ee4:	4785                	li	a5,1
    80004ee6:	06f70663          	beq	a4,a5,80004f52 <sys_link+0xb8>
    80004eea:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80004eec:	04a4d783          	lhu	a5,74(s1)
    80004ef0:	2785                	addiw	a5,a5,1
    80004ef2:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004ef6:	8526                	mv	a0,s1
    80004ef8:	c26fe0ef          	jal	8000331e <iupdate>
  iunlock(ip);
    80004efc:	8526                	mv	a0,s1
    80004efe:	d82fe0ef          	jal	80003480 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80004f02:	fd040593          	addi	a1,s0,-48
    80004f06:	f5040513          	addi	a0,s0,-176
    80004f0a:	cf9fe0ef          	jal	80003c02 <nameiparent>
    80004f0e:	892a                	mv	s2,a0
    80004f10:	cd21                	beqz	a0,80004f68 <sys_link+0xce>
  ilock(dp);
    80004f12:	cc0fe0ef          	jal	800033d2 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80004f16:	00092703          	lw	a4,0(s2)
    80004f1a:	409c                	lw	a5,0(s1)
    80004f1c:	04f71363          	bne	a4,a5,80004f62 <sys_link+0xc8>
    80004f20:	40d0                	lw	a2,4(s1)
    80004f22:	fd040593          	addi	a1,s0,-48
    80004f26:	854a                	mv	a0,s2
    80004f28:	c27fe0ef          	jal	80003b4e <dirlink>
    80004f2c:	02054b63          	bltz	a0,80004f62 <sys_link+0xc8>
  iunlockput(dp);
    80004f30:	854a                	mv	a0,s2
    80004f32:	eaafe0ef          	jal	800035dc <iunlockput>
  iput(ip);
    80004f36:	8526                	mv	a0,s1
    80004f38:	e1cfe0ef          	jal	80003554 <iput>
  end_op();
    80004f3c:	eebfe0ef          	jal	80003e26 <end_op>
  return 0;
    80004f40:	4781                	li	a5,0
    80004f42:	64f2                	ld	s1,280(sp)
    80004f44:	6952                	ld	s2,272(sp)
    80004f46:	a0a1                	j	80004f8e <sys_link+0xf4>
    end_op();
    80004f48:	edffe0ef          	jal	80003e26 <end_op>
    return -1;
    80004f4c:	57fd                	li	a5,-1
    80004f4e:	64f2                	ld	s1,280(sp)
    80004f50:	a83d                	j	80004f8e <sys_link+0xf4>
    iunlockput(ip);
    80004f52:	8526                	mv	a0,s1
    80004f54:	e88fe0ef          	jal	800035dc <iunlockput>
    end_op();
    80004f58:	ecffe0ef          	jal	80003e26 <end_op>
    return -1;
    80004f5c:	57fd                	li	a5,-1
    80004f5e:	64f2                	ld	s1,280(sp)
    80004f60:	a03d                	j	80004f8e <sys_link+0xf4>
    iunlockput(dp);
    80004f62:	854a                	mv	a0,s2
    80004f64:	e78fe0ef          	jal	800035dc <iunlockput>
  ilock(ip);
    80004f68:	8526                	mv	a0,s1
    80004f6a:	c68fe0ef          	jal	800033d2 <ilock>
  ip->nlink--;
    80004f6e:	04a4d783          	lhu	a5,74(s1)
    80004f72:	37fd                	addiw	a5,a5,-1
    80004f74:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004f78:	8526                	mv	a0,s1
    80004f7a:	ba4fe0ef          	jal	8000331e <iupdate>
  iunlockput(ip);
    80004f7e:	8526                	mv	a0,s1
    80004f80:	e5cfe0ef          	jal	800035dc <iunlockput>
  end_op();
    80004f84:	ea3fe0ef          	jal	80003e26 <end_op>
  return -1;
    80004f88:	57fd                	li	a5,-1
    80004f8a:	64f2                	ld	s1,280(sp)
    80004f8c:	6952                	ld	s2,272(sp)
}
    80004f8e:	853e                	mv	a0,a5
    80004f90:	70b2                	ld	ra,296(sp)
    80004f92:	7412                	ld	s0,288(sp)
    80004f94:	6155                	addi	sp,sp,304
    80004f96:	8082                	ret

0000000080004f98 <sys_unlink>:
{
    80004f98:	7151                	addi	sp,sp,-240
    80004f9a:	f586                	sd	ra,232(sp)
    80004f9c:	f1a2                	sd	s0,224(sp)
    80004f9e:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80004fa0:	08000613          	li	a2,128
    80004fa4:	f3040593          	addi	a1,s0,-208
    80004fa8:	4501                	li	a0,0
    80004faa:	9dbfd0ef          	jal	80002984 <argstr>
    80004fae:	16054063          	bltz	a0,8000510e <sys_unlink+0x176>
    80004fb2:	eda6                	sd	s1,216(sp)
  begin_op();
    80004fb4:	e09fe0ef          	jal	80003dbc <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80004fb8:	fb040593          	addi	a1,s0,-80
    80004fbc:	f3040513          	addi	a0,s0,-208
    80004fc0:	c43fe0ef          	jal	80003c02 <nameiparent>
    80004fc4:	84aa                	mv	s1,a0
    80004fc6:	c945                	beqz	a0,80005076 <sys_unlink+0xde>
  ilock(dp);
    80004fc8:	c0afe0ef          	jal	800033d2 <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80004fcc:	00002597          	auipc	a1,0x2
    80004fd0:	63458593          	addi	a1,a1,1588 # 80007600 <etext+0x600>
    80004fd4:	fb040513          	addi	a0,s0,-80
    80004fd8:	995fe0ef          	jal	8000396c <namecmp>
    80004fdc:	10050e63          	beqz	a0,800050f8 <sys_unlink+0x160>
    80004fe0:	00002597          	auipc	a1,0x2
    80004fe4:	62858593          	addi	a1,a1,1576 # 80007608 <etext+0x608>
    80004fe8:	fb040513          	addi	a0,s0,-80
    80004fec:	981fe0ef          	jal	8000396c <namecmp>
    80004ff0:	10050463          	beqz	a0,800050f8 <sys_unlink+0x160>
    80004ff4:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    80004ff6:	f2c40613          	addi	a2,s0,-212
    80004ffa:	fb040593          	addi	a1,s0,-80
    80004ffe:	8526                	mv	a0,s1
    80005000:	983fe0ef          	jal	80003982 <dirlookup>
    80005004:	892a                	mv	s2,a0
    80005006:	0e050863          	beqz	a0,800050f6 <sys_unlink+0x15e>
  ilock(ip);
    8000500a:	bc8fe0ef          	jal	800033d2 <ilock>
  if(ip->nlink < 1)
    8000500e:	04a91783          	lh	a5,74(s2)
    80005012:	06f05763          	blez	a5,80005080 <sys_unlink+0xe8>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80005016:	04491703          	lh	a4,68(s2)
    8000501a:	4785                	li	a5,1
    8000501c:	06f70963          	beq	a4,a5,8000508e <sys_unlink+0xf6>
  memset(&de, 0, sizeof(de));
    80005020:	4641                	li	a2,16
    80005022:	4581                	li	a1,0
    80005024:	fc040513          	addi	a0,s0,-64
    80005028:	c7bfb0ef          	jal	80000ca2 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000502c:	4741                	li	a4,16
    8000502e:	f2c42683          	lw	a3,-212(s0)
    80005032:	fc040613          	addi	a2,s0,-64
    80005036:	4581                	li	a1,0
    80005038:	8526                	mv	a0,s1
    8000503a:	825fe0ef          	jal	8000385e <writei>
    8000503e:	47c1                	li	a5,16
    80005040:	08f51b63          	bne	a0,a5,800050d6 <sys_unlink+0x13e>
  if(ip->type == T_DIR){
    80005044:	04491703          	lh	a4,68(s2)
    80005048:	4785                	li	a5,1
    8000504a:	08f70d63          	beq	a4,a5,800050e4 <sys_unlink+0x14c>
  iunlockput(dp);
    8000504e:	8526                	mv	a0,s1
    80005050:	d8cfe0ef          	jal	800035dc <iunlockput>
  ip->nlink--;
    80005054:	04a95783          	lhu	a5,74(s2)
    80005058:	37fd                	addiw	a5,a5,-1
    8000505a:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    8000505e:	854a                	mv	a0,s2
    80005060:	abefe0ef          	jal	8000331e <iupdate>
  iunlockput(ip);
    80005064:	854a                	mv	a0,s2
    80005066:	d76fe0ef          	jal	800035dc <iunlockput>
  end_op();
    8000506a:	dbdfe0ef          	jal	80003e26 <end_op>
  return 0;
    8000506e:	4501                	li	a0,0
    80005070:	64ee                	ld	s1,216(sp)
    80005072:	694e                	ld	s2,208(sp)
    80005074:	a849                	j	80005106 <sys_unlink+0x16e>
    end_op();
    80005076:	db1fe0ef          	jal	80003e26 <end_op>
    return -1;
    8000507a:	557d                	li	a0,-1
    8000507c:	64ee                	ld	s1,216(sp)
    8000507e:	a061                	j	80005106 <sys_unlink+0x16e>
    80005080:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    80005082:	00002517          	auipc	a0,0x2
    80005086:	58e50513          	addi	a0,a0,1422 # 80007610 <etext+0x610>
    8000508a:	f56fb0ef          	jal	800007e0 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    8000508e:	04c92703          	lw	a4,76(s2)
    80005092:	02000793          	li	a5,32
    80005096:	f8e7f5e3          	bgeu	a5,a4,80005020 <sys_unlink+0x88>
    8000509a:	e5ce                	sd	s3,200(sp)
    8000509c:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800050a0:	4741                	li	a4,16
    800050a2:	86ce                	mv	a3,s3
    800050a4:	f1840613          	addi	a2,s0,-232
    800050a8:	4581                	li	a1,0
    800050aa:	854a                	mv	a0,s2
    800050ac:	eb6fe0ef          	jal	80003762 <readi>
    800050b0:	47c1                	li	a5,16
    800050b2:	00f51c63          	bne	a0,a5,800050ca <sys_unlink+0x132>
    if(de.inum != 0)
    800050b6:	f1845783          	lhu	a5,-232(s0)
    800050ba:	efa1                	bnez	a5,80005112 <sys_unlink+0x17a>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    800050bc:	29c1                	addiw	s3,s3,16
    800050be:	04c92783          	lw	a5,76(s2)
    800050c2:	fcf9efe3          	bltu	s3,a5,800050a0 <sys_unlink+0x108>
    800050c6:	69ae                	ld	s3,200(sp)
    800050c8:	bfa1                	j	80005020 <sys_unlink+0x88>
      panic("isdirempty: readi");
    800050ca:	00002517          	auipc	a0,0x2
    800050ce:	55e50513          	addi	a0,a0,1374 # 80007628 <etext+0x628>
    800050d2:	f0efb0ef          	jal	800007e0 <panic>
    800050d6:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    800050d8:	00002517          	auipc	a0,0x2
    800050dc:	56850513          	addi	a0,a0,1384 # 80007640 <etext+0x640>
    800050e0:	f00fb0ef          	jal	800007e0 <panic>
    dp->nlink--;
    800050e4:	04a4d783          	lhu	a5,74(s1)
    800050e8:	37fd                	addiw	a5,a5,-1
    800050ea:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800050ee:	8526                	mv	a0,s1
    800050f0:	a2efe0ef          	jal	8000331e <iupdate>
    800050f4:	bfa9                	j	8000504e <sys_unlink+0xb6>
    800050f6:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800050f8:	8526                	mv	a0,s1
    800050fa:	ce2fe0ef          	jal	800035dc <iunlockput>
  end_op();
    800050fe:	d29fe0ef          	jal	80003e26 <end_op>
  return -1;
    80005102:	557d                	li	a0,-1
    80005104:	64ee                	ld	s1,216(sp)
}
    80005106:	70ae                	ld	ra,232(sp)
    80005108:	740e                	ld	s0,224(sp)
    8000510a:	616d                	addi	sp,sp,240
    8000510c:	8082                	ret
    return -1;
    8000510e:	557d                	li	a0,-1
    80005110:	bfdd                	j	80005106 <sys_unlink+0x16e>
    iunlockput(ip);
    80005112:	854a                	mv	a0,s2
    80005114:	cc8fe0ef          	jal	800035dc <iunlockput>
    goto bad;
    80005118:	694e                	ld	s2,208(sp)
    8000511a:	69ae                	ld	s3,200(sp)
    8000511c:	bff1                	j	800050f8 <sys_unlink+0x160>

000000008000511e <sys_open>:

uint64
sys_open(void)
{
    8000511e:	7131                	addi	sp,sp,-192
    80005120:	fd06                	sd	ra,184(sp)
    80005122:	f922                	sd	s0,176(sp)
    80005124:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80005126:	f4c40593          	addi	a1,s0,-180
    8000512a:	4505                	li	a0,1
    8000512c:	821fd0ef          	jal	8000294c <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    80005130:	08000613          	li	a2,128
    80005134:	f5040593          	addi	a1,s0,-176
    80005138:	4501                	li	a0,0
    8000513a:	84bfd0ef          	jal	80002984 <argstr>
    8000513e:	87aa                	mv	a5,a0
    return -1;
    80005140:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    80005142:	0a07c263          	bltz	a5,800051e6 <sys_open+0xc8>
    80005146:	f526                	sd	s1,168(sp)

  begin_op();
    80005148:	c75fe0ef          	jal	80003dbc <begin_op>

  if(omode & O_CREATE){
    8000514c:	f4c42783          	lw	a5,-180(s0)
    80005150:	2007f793          	andi	a5,a5,512
    80005154:	c3d5                	beqz	a5,800051f8 <sys_open+0xda>
    ip = create(path, T_FILE, 0, 0);
    80005156:	4681                	li	a3,0
    80005158:	4601                	li	a2,0
    8000515a:	4589                	li	a1,2
    8000515c:	f5040513          	addi	a0,s0,-176
    80005160:	aa9ff0ef          	jal	80004c08 <create>
    80005164:	84aa                	mv	s1,a0
    if(ip == 0){
    80005166:	c541                	beqz	a0,800051ee <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80005168:	04449703          	lh	a4,68(s1)
    8000516c:	478d                	li	a5,3
    8000516e:	00f71763          	bne	a4,a5,8000517c <sys_open+0x5e>
    80005172:	0464d703          	lhu	a4,70(s1)
    80005176:	47a5                	li	a5,9
    80005178:	0ae7ed63          	bltu	a5,a4,80005232 <sys_open+0x114>
    8000517c:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    8000517e:	fc5fe0ef          	jal	80004142 <filealloc>
    80005182:	892a                	mv	s2,a0
    80005184:	c179                	beqz	a0,8000524a <sys_open+0x12c>
    80005186:	ed4e                	sd	s3,152(sp)
    80005188:	a43ff0ef          	jal	80004bca <fdalloc>
    8000518c:	89aa                	mv	s3,a0
    8000518e:	0a054a63          	bltz	a0,80005242 <sys_open+0x124>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80005192:	04449703          	lh	a4,68(s1)
    80005196:	478d                	li	a5,3
    80005198:	0cf70263          	beq	a4,a5,8000525c <sys_open+0x13e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000519c:	4789                	li	a5,2
    8000519e:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    800051a2:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    800051a6:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    800051aa:	f4c42783          	lw	a5,-180(s0)
    800051ae:	0017c713          	xori	a4,a5,1
    800051b2:	8b05                	andi	a4,a4,1
    800051b4:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    800051b8:	0037f713          	andi	a4,a5,3
    800051bc:	00e03733          	snez	a4,a4
    800051c0:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    800051c4:	4007f793          	andi	a5,a5,1024
    800051c8:	c791                	beqz	a5,800051d4 <sys_open+0xb6>
    800051ca:	04449703          	lh	a4,68(s1)
    800051ce:	4789                	li	a5,2
    800051d0:	08f70d63          	beq	a4,a5,8000526a <sys_open+0x14c>
    itrunc(ip);
  }

  iunlock(ip);
    800051d4:	8526                	mv	a0,s1
    800051d6:	aaafe0ef          	jal	80003480 <iunlock>
  end_op();
    800051da:	c4dfe0ef          	jal	80003e26 <end_op>

  return fd;
    800051de:	854e                	mv	a0,s3
    800051e0:	74aa                	ld	s1,168(sp)
    800051e2:	790a                	ld	s2,160(sp)
    800051e4:	69ea                	ld	s3,152(sp)
}
    800051e6:	70ea                	ld	ra,184(sp)
    800051e8:	744a                	ld	s0,176(sp)
    800051ea:	6129                	addi	sp,sp,192
    800051ec:	8082                	ret
      end_op();
    800051ee:	c39fe0ef          	jal	80003e26 <end_op>
      return -1;
    800051f2:	557d                	li	a0,-1
    800051f4:	74aa                	ld	s1,168(sp)
    800051f6:	bfc5                	j	800051e6 <sys_open+0xc8>
    if((ip = namei(path)) == 0){
    800051f8:	f5040513          	addi	a0,s0,-176
    800051fc:	9edfe0ef          	jal	80003be8 <namei>
    80005200:	84aa                	mv	s1,a0
    80005202:	c11d                	beqz	a0,80005228 <sys_open+0x10a>
    ilock(ip);
    80005204:	9cefe0ef          	jal	800033d2 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80005208:	04449703          	lh	a4,68(s1)
    8000520c:	4785                	li	a5,1
    8000520e:	f4f71de3          	bne	a4,a5,80005168 <sys_open+0x4a>
    80005212:	f4c42783          	lw	a5,-180(s0)
    80005216:	d3bd                	beqz	a5,8000517c <sys_open+0x5e>
      iunlockput(ip);
    80005218:	8526                	mv	a0,s1
    8000521a:	bc2fe0ef          	jal	800035dc <iunlockput>
      end_op();
    8000521e:	c09fe0ef          	jal	80003e26 <end_op>
      return -1;
    80005222:	557d                	li	a0,-1
    80005224:	74aa                	ld	s1,168(sp)
    80005226:	b7c1                	j	800051e6 <sys_open+0xc8>
      end_op();
    80005228:	bfffe0ef          	jal	80003e26 <end_op>
      return -1;
    8000522c:	557d                	li	a0,-1
    8000522e:	74aa                	ld	s1,168(sp)
    80005230:	bf5d                	j	800051e6 <sys_open+0xc8>
    iunlockput(ip);
    80005232:	8526                	mv	a0,s1
    80005234:	ba8fe0ef          	jal	800035dc <iunlockput>
    end_op();
    80005238:	beffe0ef          	jal	80003e26 <end_op>
    return -1;
    8000523c:	557d                	li	a0,-1
    8000523e:	74aa                	ld	s1,168(sp)
    80005240:	b75d                	j	800051e6 <sys_open+0xc8>
      fileclose(f);
    80005242:	854a                	mv	a0,s2
    80005244:	fa3fe0ef          	jal	800041e6 <fileclose>
    80005248:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    8000524a:	8526                	mv	a0,s1
    8000524c:	b90fe0ef          	jal	800035dc <iunlockput>
    end_op();
    80005250:	bd7fe0ef          	jal	80003e26 <end_op>
    return -1;
    80005254:	557d                	li	a0,-1
    80005256:	74aa                	ld	s1,168(sp)
    80005258:	790a                	ld	s2,160(sp)
    8000525a:	b771                	j	800051e6 <sys_open+0xc8>
    f->type = FD_DEVICE;
    8000525c:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    80005260:	04649783          	lh	a5,70(s1)
    80005264:	02f91223          	sh	a5,36(s2)
    80005268:	bf3d                	j	800051a6 <sys_open+0x88>
    itrunc(ip);
    8000526a:	8526                	mv	a0,s1
    8000526c:	a54fe0ef          	jal	800034c0 <itrunc>
    80005270:	b795                	j	800051d4 <sys_open+0xb6>

0000000080005272 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005272:	7175                	addi	sp,sp,-144
    80005274:	e506                	sd	ra,136(sp)
    80005276:	e122                	sd	s0,128(sp)
    80005278:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000527a:	b43fe0ef          	jal	80003dbc <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    8000527e:	08000613          	li	a2,128
    80005282:	f7040593          	addi	a1,s0,-144
    80005286:	4501                	li	a0,0
    80005288:	efcfd0ef          	jal	80002984 <argstr>
    8000528c:	02054363          	bltz	a0,800052b2 <sys_mkdir+0x40>
    80005290:	4681                	li	a3,0
    80005292:	4601                	li	a2,0
    80005294:	4585                	li	a1,1
    80005296:	f7040513          	addi	a0,s0,-144
    8000529a:	96fff0ef          	jal	80004c08 <create>
    8000529e:	c911                	beqz	a0,800052b2 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800052a0:	b3cfe0ef          	jal	800035dc <iunlockput>
  end_op();
    800052a4:	b83fe0ef          	jal	80003e26 <end_op>
  return 0;
    800052a8:	4501                	li	a0,0
}
    800052aa:	60aa                	ld	ra,136(sp)
    800052ac:	640a                	ld	s0,128(sp)
    800052ae:	6149                	addi	sp,sp,144
    800052b0:	8082                	ret
    end_op();
    800052b2:	b75fe0ef          	jal	80003e26 <end_op>
    return -1;
    800052b6:	557d                	li	a0,-1
    800052b8:	bfcd                	j	800052aa <sys_mkdir+0x38>

00000000800052ba <sys_mknod>:

uint64
sys_mknod(void)
{
    800052ba:	7135                	addi	sp,sp,-160
    800052bc:	ed06                	sd	ra,152(sp)
    800052be:	e922                	sd	s0,144(sp)
    800052c0:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    800052c2:	afbfe0ef          	jal	80003dbc <begin_op>
  argint(1, &major);
    800052c6:	f6c40593          	addi	a1,s0,-148
    800052ca:	4505                	li	a0,1
    800052cc:	e80fd0ef          	jal	8000294c <argint>
  argint(2, &minor);
    800052d0:	f6840593          	addi	a1,s0,-152
    800052d4:	4509                	li	a0,2
    800052d6:	e76fd0ef          	jal	8000294c <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800052da:	08000613          	li	a2,128
    800052de:	f7040593          	addi	a1,s0,-144
    800052e2:	4501                	li	a0,0
    800052e4:	ea0fd0ef          	jal	80002984 <argstr>
    800052e8:	02054563          	bltz	a0,80005312 <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    800052ec:	f6841683          	lh	a3,-152(s0)
    800052f0:	f6c41603          	lh	a2,-148(s0)
    800052f4:	458d                	li	a1,3
    800052f6:	f7040513          	addi	a0,s0,-144
    800052fa:	90fff0ef          	jal	80004c08 <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800052fe:	c911                	beqz	a0,80005312 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005300:	adcfe0ef          	jal	800035dc <iunlockput>
  end_op();
    80005304:	b23fe0ef          	jal	80003e26 <end_op>
  return 0;
    80005308:	4501                	li	a0,0
}
    8000530a:	60ea                	ld	ra,152(sp)
    8000530c:	644a                	ld	s0,144(sp)
    8000530e:	610d                	addi	sp,sp,160
    80005310:	8082                	ret
    end_op();
    80005312:	b15fe0ef          	jal	80003e26 <end_op>
    return -1;
    80005316:	557d                	li	a0,-1
    80005318:	bfcd                	j	8000530a <sys_mknod+0x50>

000000008000531a <sys_chdir>:

uint64
sys_chdir(void)
{
    8000531a:	7135                	addi	sp,sp,-160
    8000531c:	ed06                	sd	ra,152(sp)
    8000531e:	e922                	sd	s0,144(sp)
    80005320:	e14a                	sd	s2,128(sp)
    80005322:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005324:	daafc0ef          	jal	800018ce <myproc>
    80005328:	892a                	mv	s2,a0
  
  begin_op();
    8000532a:	a93fe0ef          	jal	80003dbc <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    8000532e:	08000613          	li	a2,128
    80005332:	f6040593          	addi	a1,s0,-160
    80005336:	4501                	li	a0,0
    80005338:	e4cfd0ef          	jal	80002984 <argstr>
    8000533c:	04054363          	bltz	a0,80005382 <sys_chdir+0x68>
    80005340:	e526                	sd	s1,136(sp)
    80005342:	f6040513          	addi	a0,s0,-160
    80005346:	8a3fe0ef          	jal	80003be8 <namei>
    8000534a:	84aa                	mv	s1,a0
    8000534c:	c915                	beqz	a0,80005380 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    8000534e:	884fe0ef          	jal	800033d2 <ilock>
  if(ip->type != T_DIR){
    80005352:	04449703          	lh	a4,68(s1)
    80005356:	4785                	li	a5,1
    80005358:	02f71963          	bne	a4,a5,8000538a <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    8000535c:	8526                	mv	a0,s1
    8000535e:	922fe0ef          	jal	80003480 <iunlock>
  iput(p->cwd);
    80005362:	15093503          	ld	a0,336(s2)
    80005366:	9eefe0ef          	jal	80003554 <iput>
  end_op();
    8000536a:	abdfe0ef          	jal	80003e26 <end_op>
  p->cwd = ip;
    8000536e:	14993823          	sd	s1,336(s2)
  return 0;
    80005372:	4501                	li	a0,0
    80005374:	64aa                	ld	s1,136(sp)
}
    80005376:	60ea                	ld	ra,152(sp)
    80005378:	644a                	ld	s0,144(sp)
    8000537a:	690a                	ld	s2,128(sp)
    8000537c:	610d                	addi	sp,sp,160
    8000537e:	8082                	ret
    80005380:	64aa                	ld	s1,136(sp)
    end_op();
    80005382:	aa5fe0ef          	jal	80003e26 <end_op>
    return -1;
    80005386:	557d                	li	a0,-1
    80005388:	b7fd                	j	80005376 <sys_chdir+0x5c>
    iunlockput(ip);
    8000538a:	8526                	mv	a0,s1
    8000538c:	a50fe0ef          	jal	800035dc <iunlockput>
    end_op();
    80005390:	a97fe0ef          	jal	80003e26 <end_op>
    return -1;
    80005394:	557d                	li	a0,-1
    80005396:	64aa                	ld	s1,136(sp)
    80005398:	bff9                	j	80005376 <sys_chdir+0x5c>

000000008000539a <sys_exec>:

uint64
sys_exec(void)
{
    8000539a:	7121                	addi	sp,sp,-448
    8000539c:	ff06                	sd	ra,440(sp)
    8000539e:	fb22                	sd	s0,432(sp)
    800053a0:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    800053a2:	e4840593          	addi	a1,s0,-440
    800053a6:	4505                	li	a0,1
    800053a8:	dc0fd0ef          	jal	80002968 <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    800053ac:	08000613          	li	a2,128
    800053b0:	f5040593          	addi	a1,s0,-176
    800053b4:	4501                	li	a0,0
    800053b6:	dcefd0ef          	jal	80002984 <argstr>
    800053ba:	87aa                	mv	a5,a0
    return -1;
    800053bc:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    800053be:	0c07c463          	bltz	a5,80005486 <sys_exec+0xec>
    800053c2:	f726                	sd	s1,424(sp)
    800053c4:	f34a                	sd	s2,416(sp)
    800053c6:	ef4e                	sd	s3,408(sp)
    800053c8:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    800053ca:	10000613          	li	a2,256
    800053ce:	4581                	li	a1,0
    800053d0:	e5040513          	addi	a0,s0,-432
    800053d4:	8cffb0ef          	jal	80000ca2 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    800053d8:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    800053dc:	89a6                	mv	s3,s1
    800053de:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    800053e0:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    800053e4:	00391513          	slli	a0,s2,0x3
    800053e8:	e4040593          	addi	a1,s0,-448
    800053ec:	e4843783          	ld	a5,-440(s0)
    800053f0:	953e                	add	a0,a0,a5
    800053f2:	cd0fd0ef          	jal	800028c2 <fetchaddr>
    800053f6:	02054663          	bltz	a0,80005422 <sys_exec+0x88>
      goto bad;
    }
    if(uarg == 0){
    800053fa:	e4043783          	ld	a5,-448(s0)
    800053fe:	c3a9                	beqz	a5,80005440 <sys_exec+0xa6>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80005400:	efefb0ef          	jal	80000afe <kalloc>
    80005404:	85aa                	mv	a1,a0
    80005406:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    8000540a:	cd01                	beqz	a0,80005422 <sys_exec+0x88>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    8000540c:	6605                	lui	a2,0x1
    8000540e:	e4043503          	ld	a0,-448(s0)
    80005412:	cfafd0ef          	jal	8000290c <fetchstr>
    80005416:	00054663          	bltz	a0,80005422 <sys_exec+0x88>
    if(i >= NELEM(argv)){
    8000541a:	0905                	addi	s2,s2,1
    8000541c:	09a1                	addi	s3,s3,8
    8000541e:	fd4913e3          	bne	s2,s4,800053e4 <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005422:	f5040913          	addi	s2,s0,-176
    80005426:	6088                	ld	a0,0(s1)
    80005428:	c931                	beqz	a0,8000547c <sys_exec+0xe2>
    kfree(argv[i]);
    8000542a:	df2fb0ef          	jal	80000a1c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000542e:	04a1                	addi	s1,s1,8
    80005430:	ff249be3          	bne	s1,s2,80005426 <sys_exec+0x8c>
  return -1;
    80005434:	557d                	li	a0,-1
    80005436:	74ba                	ld	s1,424(sp)
    80005438:	791a                	ld	s2,416(sp)
    8000543a:	69fa                	ld	s3,408(sp)
    8000543c:	6a5a                	ld	s4,400(sp)
    8000543e:	a0a1                	j	80005486 <sys_exec+0xec>
      argv[i] = 0;
    80005440:	0009079b          	sext.w	a5,s2
    80005444:	078e                	slli	a5,a5,0x3
    80005446:	fd078793          	addi	a5,a5,-48
    8000544a:	97a2                	add	a5,a5,s0
    8000544c:	e807b023          	sd	zero,-384(a5)
  int ret = kexec(path, argv);
    80005450:	e5040593          	addi	a1,s0,-432
    80005454:	f5040513          	addi	a0,s0,-176
    80005458:	ba8ff0ef          	jal	80004800 <kexec>
    8000545c:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000545e:	f5040993          	addi	s3,s0,-176
    80005462:	6088                	ld	a0,0(s1)
    80005464:	c511                	beqz	a0,80005470 <sys_exec+0xd6>
    kfree(argv[i]);
    80005466:	db6fb0ef          	jal	80000a1c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000546a:	04a1                	addi	s1,s1,8
    8000546c:	ff349be3          	bne	s1,s3,80005462 <sys_exec+0xc8>
  return ret;
    80005470:	854a                	mv	a0,s2
    80005472:	74ba                	ld	s1,424(sp)
    80005474:	791a                	ld	s2,416(sp)
    80005476:	69fa                	ld	s3,408(sp)
    80005478:	6a5a                	ld	s4,400(sp)
    8000547a:	a031                	j	80005486 <sys_exec+0xec>
  return -1;
    8000547c:	557d                	li	a0,-1
    8000547e:	74ba                	ld	s1,424(sp)
    80005480:	791a                	ld	s2,416(sp)
    80005482:	69fa                	ld	s3,408(sp)
    80005484:	6a5a                	ld	s4,400(sp)
}
    80005486:	70fa                	ld	ra,440(sp)
    80005488:	745a                	ld	s0,432(sp)
    8000548a:	6139                	addi	sp,sp,448
    8000548c:	8082                	ret

000000008000548e <sys_pipe>:

uint64
sys_pipe(void)
{
    8000548e:	7139                	addi	sp,sp,-64
    80005490:	fc06                	sd	ra,56(sp)
    80005492:	f822                	sd	s0,48(sp)
    80005494:	f426                	sd	s1,40(sp)
    80005496:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005498:	c36fc0ef          	jal	800018ce <myproc>
    8000549c:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    8000549e:	fd840593          	addi	a1,s0,-40
    800054a2:	4501                	li	a0,0
    800054a4:	cc4fd0ef          	jal	80002968 <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    800054a8:	fc840593          	addi	a1,s0,-56
    800054ac:	fd040513          	addi	a0,s0,-48
    800054b0:	85cff0ef          	jal	8000450c <pipealloc>
    return -1;
    800054b4:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    800054b6:	0a054463          	bltz	a0,8000555e <sys_pipe+0xd0>
  fd0 = -1;
    800054ba:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    800054be:	fd043503          	ld	a0,-48(s0)
    800054c2:	f08ff0ef          	jal	80004bca <fdalloc>
    800054c6:	fca42223          	sw	a0,-60(s0)
    800054ca:	08054163          	bltz	a0,8000554c <sys_pipe+0xbe>
    800054ce:	fc843503          	ld	a0,-56(s0)
    800054d2:	ef8ff0ef          	jal	80004bca <fdalloc>
    800054d6:	fca42023          	sw	a0,-64(s0)
    800054da:	06054063          	bltz	a0,8000553a <sys_pipe+0xac>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800054de:	4691                	li	a3,4
    800054e0:	fc440613          	addi	a2,s0,-60
    800054e4:	fd843583          	ld	a1,-40(s0)
    800054e8:	68a8                	ld	a0,80(s1)
    800054ea:	8f8fc0ef          	jal	800015e2 <copyout>
    800054ee:	00054e63          	bltz	a0,8000550a <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    800054f2:	4691                	li	a3,4
    800054f4:	fc040613          	addi	a2,s0,-64
    800054f8:	fd843583          	ld	a1,-40(s0)
    800054fc:	0591                	addi	a1,a1,4
    800054fe:	68a8                	ld	a0,80(s1)
    80005500:	8e2fc0ef          	jal	800015e2 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005504:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005506:	04055c63          	bgez	a0,8000555e <sys_pipe+0xd0>
    p->ofile[fd0] = 0;
    8000550a:	fc442783          	lw	a5,-60(s0)
    8000550e:	07e9                	addi	a5,a5,26
    80005510:	078e                	slli	a5,a5,0x3
    80005512:	97a6                	add	a5,a5,s1
    80005514:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005518:	fc042783          	lw	a5,-64(s0)
    8000551c:	07e9                	addi	a5,a5,26
    8000551e:	078e                	slli	a5,a5,0x3
    80005520:	94be                	add	s1,s1,a5
    80005522:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005526:	fd043503          	ld	a0,-48(s0)
    8000552a:	cbdfe0ef          	jal	800041e6 <fileclose>
    fileclose(wf);
    8000552e:	fc843503          	ld	a0,-56(s0)
    80005532:	cb5fe0ef          	jal	800041e6 <fileclose>
    return -1;
    80005536:	57fd                	li	a5,-1
    80005538:	a01d                	j	8000555e <sys_pipe+0xd0>
    if(fd0 >= 0)
    8000553a:	fc442783          	lw	a5,-60(s0)
    8000553e:	0007c763          	bltz	a5,8000554c <sys_pipe+0xbe>
      p->ofile[fd0] = 0;
    80005542:	07e9                	addi	a5,a5,26
    80005544:	078e                	slli	a5,a5,0x3
    80005546:	97a6                	add	a5,a5,s1
    80005548:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    8000554c:	fd043503          	ld	a0,-48(s0)
    80005550:	c97fe0ef          	jal	800041e6 <fileclose>
    fileclose(wf);
    80005554:	fc843503          	ld	a0,-56(s0)
    80005558:	c8ffe0ef          	jal	800041e6 <fileclose>
    return -1;
    8000555c:	57fd                	li	a5,-1
}
    8000555e:	853e                	mv	a0,a5
    80005560:	70e2                	ld	ra,56(sp)
    80005562:	7442                	ld	s0,48(sp)
    80005564:	74a2                	ld	s1,40(sp)
    80005566:	6121                	addi	sp,sp,64
    80005568:	8082                	ret
    8000556a:	0000                	unimp
    8000556c:	0000                	unimp
	...

0000000080005570 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005570:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005572:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005574:	e80e                	sd	gp,16(sp)
        sd tp, 24(sp)
    80005576:	ec12                	sd	tp,24(sp)
        sd t0, 32(sp)
    80005578:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    8000557a:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000557c:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000557e:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005580:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005582:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005584:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005586:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005588:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    8000558a:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000558c:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000558e:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005590:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005592:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005594:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005596:	a3cfd0ef          	jal	800027d2 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    8000559a:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    8000559c:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    8000559e:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    800055a0:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    800055a2:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    800055a4:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    800055a6:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    800055a8:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    800055aa:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    800055ac:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    800055ae:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    800055b0:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    800055b2:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    800055b4:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    800055b6:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    800055b8:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    800055ba:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    800055bc:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    800055be:	10200073          	sret
	...

00000000800055ce <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    800055ce:	1141                	addi	sp,sp,-16
    800055d0:	e422                	sd	s0,8(sp)
    800055d2:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    800055d4:	0c0007b7          	lui	a5,0xc000
    800055d8:	4705                	li	a4,1
    800055da:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    800055dc:	0c0007b7          	lui	a5,0xc000
    800055e0:	c3d8                	sw	a4,4(a5)
}
    800055e2:	6422                	ld	s0,8(sp)
    800055e4:	0141                	addi	sp,sp,16
    800055e6:	8082                	ret

00000000800055e8 <plicinithart>:

void
plicinithart(void)
{
    800055e8:	1141                	addi	sp,sp,-16
    800055ea:	e406                	sd	ra,8(sp)
    800055ec:	e022                	sd	s0,0(sp)
    800055ee:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800055f0:	ab2fc0ef          	jal	800018a2 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    800055f4:	0085171b          	slliw	a4,a0,0x8
    800055f8:	0c0027b7          	lui	a5,0xc002
    800055fc:	97ba                	add	a5,a5,a4
    800055fe:	40200713          	li	a4,1026
    80005602:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80005606:	00d5151b          	slliw	a0,a0,0xd
    8000560a:	0c2017b7          	lui	a5,0xc201
    8000560e:	97aa                	add	a5,a5,a0
    80005610:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    80005614:	60a2                	ld	ra,8(sp)
    80005616:	6402                	ld	s0,0(sp)
    80005618:	0141                	addi	sp,sp,16
    8000561a:	8082                	ret

000000008000561c <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    8000561c:	1141                	addi	sp,sp,-16
    8000561e:	e406                	sd	ra,8(sp)
    80005620:	e022                	sd	s0,0(sp)
    80005622:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005624:	a7efc0ef          	jal	800018a2 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80005628:	00d5151b          	slliw	a0,a0,0xd
    8000562c:	0c2017b7          	lui	a5,0xc201
    80005630:	97aa                	add	a5,a5,a0
  return irq;
}
    80005632:	43c8                	lw	a0,4(a5)
    80005634:	60a2                	ld	ra,8(sp)
    80005636:	6402                	ld	s0,0(sp)
    80005638:	0141                	addi	sp,sp,16
    8000563a:	8082                	ret

000000008000563c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    8000563c:	1101                	addi	sp,sp,-32
    8000563e:	ec06                	sd	ra,24(sp)
    80005640:	e822                	sd	s0,16(sp)
    80005642:	e426                	sd	s1,8(sp)
    80005644:	1000                	addi	s0,sp,32
    80005646:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005648:	a5afc0ef          	jal	800018a2 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    8000564c:	00d5151b          	slliw	a0,a0,0xd
    80005650:	0c2017b7          	lui	a5,0xc201
    80005654:	97aa                	add	a5,a5,a0
    80005656:	c3c4                	sw	s1,4(a5)
}
    80005658:	60e2                	ld	ra,24(sp)
    8000565a:	6442                	ld	s0,16(sp)
    8000565c:	64a2                	ld	s1,8(sp)
    8000565e:	6105                	addi	sp,sp,32
    80005660:	8082                	ret

0000000080005662 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005662:	1141                	addi	sp,sp,-16
    80005664:	e406                	sd	ra,8(sp)
    80005666:	e022                	sd	s0,0(sp)
    80005668:	0800                	addi	s0,sp,16
  if(i >= NUM)
    8000566a:	479d                	li	a5,7
    8000566c:	04a7ca63          	blt	a5,a0,800056c0 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    80005670:	0001f797          	auipc	a5,0x1f
    80005674:	82878793          	addi	a5,a5,-2008 # 80023e98 <disk>
    80005678:	97aa                	add	a5,a5,a0
    8000567a:	0187c783          	lbu	a5,24(a5)
    8000567e:	e7b9                	bnez	a5,800056cc <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005680:	00451693          	slli	a3,a0,0x4
    80005684:	0001f797          	auipc	a5,0x1f
    80005688:	81478793          	addi	a5,a5,-2028 # 80023e98 <disk>
    8000568c:	6398                	ld	a4,0(a5)
    8000568e:	9736                	add	a4,a4,a3
    80005690:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80005694:	6398                	ld	a4,0(a5)
    80005696:	9736                	add	a4,a4,a3
    80005698:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    8000569c:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    800056a0:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    800056a4:	97aa                	add	a5,a5,a0
    800056a6:	4705                	li	a4,1
    800056a8:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    800056ac:	0001f517          	auipc	a0,0x1f
    800056b0:	80450513          	addi	a0,a0,-2044 # 80023eb0 <disk+0x18>
    800056b4:	9d3fc0ef          	jal	80002086 <wakeup>
}
    800056b8:	60a2                	ld	ra,8(sp)
    800056ba:	6402                	ld	s0,0(sp)
    800056bc:	0141                	addi	sp,sp,16
    800056be:	8082                	ret
    panic("free_desc 1");
    800056c0:	00002517          	auipc	a0,0x2
    800056c4:	f9050513          	addi	a0,a0,-112 # 80007650 <etext+0x650>
    800056c8:	918fb0ef          	jal	800007e0 <panic>
    panic("free_desc 2");
    800056cc:	00002517          	auipc	a0,0x2
    800056d0:	f9450513          	addi	a0,a0,-108 # 80007660 <etext+0x660>
    800056d4:	90cfb0ef          	jal	800007e0 <panic>

00000000800056d8 <virtio_disk_init>:
{
    800056d8:	1101                	addi	sp,sp,-32
    800056da:	ec06                	sd	ra,24(sp)
    800056dc:	e822                	sd	s0,16(sp)
    800056de:	e426                	sd	s1,8(sp)
    800056e0:	e04a                	sd	s2,0(sp)
    800056e2:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800056e4:	00002597          	auipc	a1,0x2
    800056e8:	f8c58593          	addi	a1,a1,-116 # 80007670 <etext+0x670>
    800056ec:	0001f517          	auipc	a0,0x1f
    800056f0:	8d450513          	addi	a0,a0,-1836 # 80023fc0 <disk+0x128>
    800056f4:	c5afb0ef          	jal	80000b4e <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800056f8:	100017b7          	lui	a5,0x10001
    800056fc:	4398                	lw	a4,0(a5)
    800056fe:	2701                	sext.w	a4,a4
    80005700:	747277b7          	lui	a5,0x74727
    80005704:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005708:	18f71063          	bne	a4,a5,80005888 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    8000570c:	100017b7          	lui	a5,0x10001
    80005710:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    80005712:	439c                	lw	a5,0(a5)
    80005714:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005716:	4709                	li	a4,2
    80005718:	16e79863          	bne	a5,a4,80005888 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000571c:	100017b7          	lui	a5,0x10001
    80005720:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    80005722:	439c                	lw	a5,0(a5)
    80005724:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80005726:	16e79163          	bne	a5,a4,80005888 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    8000572a:	100017b7          	lui	a5,0x10001
    8000572e:	47d8                	lw	a4,12(a5)
    80005730:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005732:	554d47b7          	lui	a5,0x554d4
    80005736:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    8000573a:	14f71763          	bne	a4,a5,80005888 <virtio_disk_init+0x1b0>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000573e:	100017b7          	lui	a5,0x10001
    80005742:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005746:	4705                	li	a4,1
    80005748:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000574a:	470d                	li	a4,3
    8000574c:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    8000574e:	10001737          	lui	a4,0x10001
    80005752:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005754:	c7ffe737          	lui	a4,0xc7ffe
    80005758:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47fda787>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    8000575c:	8ef9                	and	a3,a3,a4
    8000575e:	10001737          	lui	a4,0x10001
    80005762:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005764:	472d                	li	a4,11
    80005766:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005768:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    8000576c:	439c                	lw	a5,0(a5)
    8000576e:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005772:	8ba1                	andi	a5,a5,8
    80005774:	12078063          	beqz	a5,80005894 <virtio_disk_init+0x1bc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005778:	100017b7          	lui	a5,0x10001
    8000577c:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    80005780:	100017b7          	lui	a5,0x10001
    80005784:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    80005788:	439c                	lw	a5,0(a5)
    8000578a:	2781                	sext.w	a5,a5
    8000578c:	10079a63          	bnez	a5,800058a0 <virtio_disk_init+0x1c8>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005790:	100017b7          	lui	a5,0x10001
    80005794:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    80005798:	439c                	lw	a5,0(a5)
    8000579a:	2781                	sext.w	a5,a5
  if(max == 0)
    8000579c:	10078863          	beqz	a5,800058ac <virtio_disk_init+0x1d4>
  if(max < NUM)
    800057a0:	471d                	li	a4,7
    800057a2:	10f77b63          	bgeu	a4,a5,800058b8 <virtio_disk_init+0x1e0>
  disk.desc = kalloc();
    800057a6:	b58fb0ef          	jal	80000afe <kalloc>
    800057aa:	0001e497          	auipc	s1,0x1e
    800057ae:	6ee48493          	addi	s1,s1,1774 # 80023e98 <disk>
    800057b2:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    800057b4:	b4afb0ef          	jal	80000afe <kalloc>
    800057b8:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    800057ba:	b44fb0ef          	jal	80000afe <kalloc>
    800057be:	87aa                	mv	a5,a0
    800057c0:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    800057c2:	6088                	ld	a0,0(s1)
    800057c4:	10050063          	beqz	a0,800058c4 <virtio_disk_init+0x1ec>
    800057c8:	0001e717          	auipc	a4,0x1e
    800057cc:	6d873703          	ld	a4,1752(a4) # 80023ea0 <disk+0x8>
    800057d0:	0e070a63          	beqz	a4,800058c4 <virtio_disk_init+0x1ec>
    800057d4:	0e078863          	beqz	a5,800058c4 <virtio_disk_init+0x1ec>
  memset(disk.desc, 0, PGSIZE);
    800057d8:	6605                	lui	a2,0x1
    800057da:	4581                	li	a1,0
    800057dc:	cc6fb0ef          	jal	80000ca2 <memset>
  memset(disk.avail, 0, PGSIZE);
    800057e0:	0001e497          	auipc	s1,0x1e
    800057e4:	6b848493          	addi	s1,s1,1720 # 80023e98 <disk>
    800057e8:	6605                	lui	a2,0x1
    800057ea:	4581                	li	a1,0
    800057ec:	6488                	ld	a0,8(s1)
    800057ee:	cb4fb0ef          	jal	80000ca2 <memset>
  memset(disk.used, 0, PGSIZE);
    800057f2:	6605                	lui	a2,0x1
    800057f4:	4581                	li	a1,0
    800057f6:	6888                	ld	a0,16(s1)
    800057f8:	caafb0ef          	jal	80000ca2 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800057fc:	100017b7          	lui	a5,0x10001
    80005800:	4721                	li	a4,8
    80005802:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005804:	4098                	lw	a4,0(s1)
    80005806:	100017b7          	lui	a5,0x10001
    8000580a:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    8000580e:	40d8                	lw	a4,4(s1)
    80005810:	100017b7          	lui	a5,0x10001
    80005814:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005818:	649c                	ld	a5,8(s1)
    8000581a:	0007869b          	sext.w	a3,a5
    8000581e:	10001737          	lui	a4,0x10001
    80005822:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005826:	9781                	srai	a5,a5,0x20
    80005828:	10001737          	lui	a4,0x10001
    8000582c:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005830:	689c                	ld	a5,16(s1)
    80005832:	0007869b          	sext.w	a3,a5
    80005836:	10001737          	lui	a4,0x10001
    8000583a:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    8000583e:	9781                	srai	a5,a5,0x20
    80005840:	10001737          	lui	a4,0x10001
    80005844:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005848:	10001737          	lui	a4,0x10001
    8000584c:	4785                	li	a5,1
    8000584e:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005850:	00f48c23          	sb	a5,24(s1)
    80005854:	00f48ca3          	sb	a5,25(s1)
    80005858:	00f48d23          	sb	a5,26(s1)
    8000585c:	00f48da3          	sb	a5,27(s1)
    80005860:	00f48e23          	sb	a5,28(s1)
    80005864:	00f48ea3          	sb	a5,29(s1)
    80005868:	00f48f23          	sb	a5,30(s1)
    8000586c:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005870:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005874:	100017b7          	lui	a5,0x10001
    80005878:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    8000587c:	60e2                	ld	ra,24(sp)
    8000587e:	6442                	ld	s0,16(sp)
    80005880:	64a2                	ld	s1,8(sp)
    80005882:	6902                	ld	s2,0(sp)
    80005884:	6105                	addi	sp,sp,32
    80005886:	8082                	ret
    panic("could not find virtio disk");
    80005888:	00002517          	auipc	a0,0x2
    8000588c:	df850513          	addi	a0,a0,-520 # 80007680 <etext+0x680>
    80005890:	f51fa0ef          	jal	800007e0 <panic>
    panic("virtio disk FEATURES_OK unset");
    80005894:	00002517          	auipc	a0,0x2
    80005898:	e0c50513          	addi	a0,a0,-500 # 800076a0 <etext+0x6a0>
    8000589c:	f45fa0ef          	jal	800007e0 <panic>
    panic("virtio disk should not be ready");
    800058a0:	00002517          	auipc	a0,0x2
    800058a4:	e2050513          	addi	a0,a0,-480 # 800076c0 <etext+0x6c0>
    800058a8:	f39fa0ef          	jal	800007e0 <panic>
    panic("virtio disk has no queue 0");
    800058ac:	00002517          	auipc	a0,0x2
    800058b0:	e3450513          	addi	a0,a0,-460 # 800076e0 <etext+0x6e0>
    800058b4:	f2dfa0ef          	jal	800007e0 <panic>
    panic("virtio disk max queue too short");
    800058b8:	00002517          	auipc	a0,0x2
    800058bc:	e4850513          	addi	a0,a0,-440 # 80007700 <etext+0x700>
    800058c0:	f21fa0ef          	jal	800007e0 <panic>
    panic("virtio disk kalloc");
    800058c4:	00002517          	auipc	a0,0x2
    800058c8:	e5c50513          	addi	a0,a0,-420 # 80007720 <etext+0x720>
    800058cc:	f15fa0ef          	jal	800007e0 <panic>

00000000800058d0 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    800058d0:	7159                	addi	sp,sp,-112
    800058d2:	f486                	sd	ra,104(sp)
    800058d4:	f0a2                	sd	s0,96(sp)
    800058d6:	eca6                	sd	s1,88(sp)
    800058d8:	e8ca                	sd	s2,80(sp)
    800058da:	e4ce                	sd	s3,72(sp)
    800058dc:	e0d2                	sd	s4,64(sp)
    800058de:	fc56                	sd	s5,56(sp)
    800058e0:	f85a                	sd	s6,48(sp)
    800058e2:	f45e                	sd	s7,40(sp)
    800058e4:	f062                	sd	s8,32(sp)
    800058e6:	ec66                	sd	s9,24(sp)
    800058e8:	1880                	addi	s0,sp,112
    800058ea:	8a2a                	mv	s4,a0
    800058ec:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800058ee:	00c52c83          	lw	s9,12(a0)
    800058f2:	001c9c9b          	slliw	s9,s9,0x1
    800058f6:	1c82                	slli	s9,s9,0x20
    800058f8:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    800058fc:	0001e517          	auipc	a0,0x1e
    80005900:	6c450513          	addi	a0,a0,1732 # 80023fc0 <disk+0x128>
    80005904:	acafb0ef          	jal	80000bce <acquire>
  for(int i = 0; i < 3; i++){
    80005908:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    8000590a:	44a1                	li	s1,8
      disk.free[i] = 0;
    8000590c:	0001eb17          	auipc	s6,0x1e
    80005910:	58cb0b13          	addi	s6,s6,1420 # 80023e98 <disk>
  for(int i = 0; i < 3; i++){
    80005914:	4a8d                	li	s5,3
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80005916:	0001ec17          	auipc	s8,0x1e
    8000591a:	6aac0c13          	addi	s8,s8,1706 # 80023fc0 <disk+0x128>
    8000591e:	a8b9                	j	8000597c <virtio_disk_rw+0xac>
      disk.free[i] = 0;
    80005920:	00fb0733          	add	a4,s6,a5
    80005924:	00070c23          	sb	zero,24(a4) # 10001018 <_entry-0x6fffefe8>
    idx[i] = alloc_desc();
    80005928:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    8000592a:	0207c563          	bltz	a5,80005954 <virtio_disk_rw+0x84>
  for(int i = 0; i < 3; i++){
    8000592e:	2905                	addiw	s2,s2,1
    80005930:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005932:	05590963          	beq	s2,s5,80005984 <virtio_disk_rw+0xb4>
    idx[i] = alloc_desc();
    80005936:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    80005938:	0001e717          	auipc	a4,0x1e
    8000593c:	56070713          	addi	a4,a4,1376 # 80023e98 <disk>
    80005940:	87ce                	mv	a5,s3
    if(disk.free[i]){
    80005942:	01874683          	lbu	a3,24(a4)
    80005946:	fee9                	bnez	a3,80005920 <virtio_disk_rw+0x50>
  for(int i = 0; i < NUM; i++){
    80005948:	2785                	addiw	a5,a5,1
    8000594a:	0705                	addi	a4,a4,1
    8000594c:	fe979be3          	bne	a5,s1,80005942 <virtio_disk_rw+0x72>
    idx[i] = alloc_desc();
    80005950:	57fd                	li	a5,-1
    80005952:	c19c                	sw	a5,0(a1)
      for(int j = 0; j < i; j++)
    80005954:	01205d63          	blez	s2,8000596e <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005958:	f9042503          	lw	a0,-112(s0)
    8000595c:	d07ff0ef          	jal	80005662 <free_desc>
      for(int j = 0; j < i; j++)
    80005960:	4785                	li	a5,1
    80005962:	0127d663          	bge	a5,s2,8000596e <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005966:	f9442503          	lw	a0,-108(s0)
    8000596a:	cf9ff0ef          	jal	80005662 <free_desc>
    sleep(&disk.free[0], &disk.vdisk_lock);
    8000596e:	85e2                	mv	a1,s8
    80005970:	0001e517          	auipc	a0,0x1e
    80005974:	54050513          	addi	a0,a0,1344 # 80023eb0 <disk+0x18>
    80005978:	ec2fc0ef          	jal	8000203a <sleep>
  for(int i = 0; i < 3; i++){
    8000597c:	f9040613          	addi	a2,s0,-112
    80005980:	894e                	mv	s2,s3
    80005982:	bf55                	j	80005936 <virtio_disk_rw+0x66>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005984:	f9042503          	lw	a0,-112(s0)
    80005988:	00451693          	slli	a3,a0,0x4

  if(write)
    8000598c:	0001e797          	auipc	a5,0x1e
    80005990:	50c78793          	addi	a5,a5,1292 # 80023e98 <disk>
    80005994:	00a50713          	addi	a4,a0,10
    80005998:	0712                	slli	a4,a4,0x4
    8000599a:	973e                	add	a4,a4,a5
    8000599c:	01703633          	snez	a2,s7
    800059a0:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    800059a2:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    800059a6:	01973823          	sd	s9,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    800059aa:	6398                	ld	a4,0(a5)
    800059ac:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800059ae:	0a868613          	addi	a2,a3,168
    800059b2:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    800059b4:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    800059b6:	6390                	ld	a2,0(a5)
    800059b8:	00d605b3          	add	a1,a2,a3
    800059bc:	4741                	li	a4,16
    800059be:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800059c0:	4805                	li	a6,1
    800059c2:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    800059c6:	f9442703          	lw	a4,-108(s0)
    800059ca:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64) b->data;
    800059ce:	0712                	slli	a4,a4,0x4
    800059d0:	963a                	add	a2,a2,a4
    800059d2:	058a0593          	addi	a1,s4,88
    800059d6:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    800059d8:	0007b883          	ld	a7,0(a5)
    800059dc:	9746                	add	a4,a4,a7
    800059de:	40000613          	li	a2,1024
    800059e2:	c710                	sw	a2,8(a4)
  if(write)
    800059e4:	001bb613          	seqz	a2,s7
    800059e8:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    800059ec:	00166613          	ori	a2,a2,1
    800059f0:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    800059f4:	f9842583          	lw	a1,-104(s0)
    800059f8:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    800059fc:	00250613          	addi	a2,a0,2
    80005a00:	0612                	slli	a2,a2,0x4
    80005a02:	963e                	add	a2,a2,a5
    80005a04:	577d                	li	a4,-1
    80005a06:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80005a0a:	0592                	slli	a1,a1,0x4
    80005a0c:	98ae                	add	a7,a7,a1
    80005a0e:	03068713          	addi	a4,a3,48
    80005a12:	973e                	add	a4,a4,a5
    80005a14:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005a18:	6398                	ld	a4,0(a5)
    80005a1a:	972e                	add	a4,a4,a1
    80005a1c:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005a20:	4689                	li	a3,2
    80005a22:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005a26:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005a2a:	010a2223          	sw	a6,4(s4)
  disk.info[idx[0]].b = b;
    80005a2e:	01463423          	sd	s4,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005a32:	6794                	ld	a3,8(a5)
    80005a34:	0026d703          	lhu	a4,2(a3)
    80005a38:	8b1d                	andi	a4,a4,7
    80005a3a:	0706                	slli	a4,a4,0x1
    80005a3c:	96ba                	add	a3,a3,a4
    80005a3e:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80005a42:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005a46:	6798                	ld	a4,8(a5)
    80005a48:	00275783          	lhu	a5,2(a4)
    80005a4c:	2785                	addiw	a5,a5,1
    80005a4e:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80005a52:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005a56:	100017b7          	lui	a5,0x10001
    80005a5a:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80005a5e:	004a2783          	lw	a5,4(s4)
    sleep(b, &disk.vdisk_lock);
    80005a62:	0001e917          	auipc	s2,0x1e
    80005a66:	55e90913          	addi	s2,s2,1374 # 80023fc0 <disk+0x128>
  while(b->disk == 1) {
    80005a6a:	4485                	li	s1,1
    80005a6c:	01079a63          	bne	a5,a6,80005a80 <virtio_disk_rw+0x1b0>
    sleep(b, &disk.vdisk_lock);
    80005a70:	85ca                	mv	a1,s2
    80005a72:	8552                	mv	a0,s4
    80005a74:	dc6fc0ef          	jal	8000203a <sleep>
  while(b->disk == 1) {
    80005a78:	004a2783          	lw	a5,4(s4)
    80005a7c:	fe978ae3          	beq	a5,s1,80005a70 <virtio_disk_rw+0x1a0>
  }

  disk.info[idx[0]].b = 0;
    80005a80:	f9042903          	lw	s2,-112(s0)
    80005a84:	00290713          	addi	a4,s2,2
    80005a88:	0712                	slli	a4,a4,0x4
    80005a8a:	0001e797          	auipc	a5,0x1e
    80005a8e:	40e78793          	addi	a5,a5,1038 # 80023e98 <disk>
    80005a92:	97ba                	add	a5,a5,a4
    80005a94:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005a98:	0001e997          	auipc	s3,0x1e
    80005a9c:	40098993          	addi	s3,s3,1024 # 80023e98 <disk>
    80005aa0:	00491713          	slli	a4,s2,0x4
    80005aa4:	0009b783          	ld	a5,0(s3)
    80005aa8:	97ba                	add	a5,a5,a4
    80005aaa:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005aae:	854a                	mv	a0,s2
    80005ab0:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005ab4:	bafff0ef          	jal	80005662 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80005ab8:	8885                	andi	s1,s1,1
    80005aba:	f0fd                	bnez	s1,80005aa0 <virtio_disk_rw+0x1d0>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005abc:	0001e517          	auipc	a0,0x1e
    80005ac0:	50450513          	addi	a0,a0,1284 # 80023fc0 <disk+0x128>
    80005ac4:	9a2fb0ef          	jal	80000c66 <release>
}
    80005ac8:	70a6                	ld	ra,104(sp)
    80005aca:	7406                	ld	s0,96(sp)
    80005acc:	64e6                	ld	s1,88(sp)
    80005ace:	6946                	ld	s2,80(sp)
    80005ad0:	69a6                	ld	s3,72(sp)
    80005ad2:	6a06                	ld	s4,64(sp)
    80005ad4:	7ae2                	ld	s5,56(sp)
    80005ad6:	7b42                	ld	s6,48(sp)
    80005ad8:	7ba2                	ld	s7,40(sp)
    80005ada:	7c02                	ld	s8,32(sp)
    80005adc:	6ce2                	ld	s9,24(sp)
    80005ade:	6165                	addi	sp,sp,112
    80005ae0:	8082                	ret

0000000080005ae2 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005ae2:	1101                	addi	sp,sp,-32
    80005ae4:	ec06                	sd	ra,24(sp)
    80005ae6:	e822                	sd	s0,16(sp)
    80005ae8:	e426                	sd	s1,8(sp)
    80005aea:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005aec:	0001e497          	auipc	s1,0x1e
    80005af0:	3ac48493          	addi	s1,s1,940 # 80023e98 <disk>
    80005af4:	0001e517          	auipc	a0,0x1e
    80005af8:	4cc50513          	addi	a0,a0,1228 # 80023fc0 <disk+0x128>
    80005afc:	8d2fb0ef          	jal	80000bce <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005b00:	100017b7          	lui	a5,0x10001
    80005b04:	53b8                	lw	a4,96(a5)
    80005b06:	8b0d                	andi	a4,a4,3
    80005b08:	100017b7          	lui	a5,0x10001
    80005b0c:	d3f8                	sw	a4,100(a5)

  __sync_synchronize();
    80005b0e:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80005b12:	689c                	ld	a5,16(s1)
    80005b14:	0204d703          	lhu	a4,32(s1)
    80005b18:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005b1c:	04f70663          	beq	a4,a5,80005b68 <virtio_disk_intr+0x86>
    __sync_synchronize();
    80005b20:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005b24:	6898                	ld	a4,16(s1)
    80005b26:	0204d783          	lhu	a5,32(s1)
    80005b2a:	8b9d                	andi	a5,a5,7
    80005b2c:	078e                	slli	a5,a5,0x3
    80005b2e:	97ba                	add	a5,a5,a4
    80005b30:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80005b32:	00278713          	addi	a4,a5,2
    80005b36:	0712                	slli	a4,a4,0x4
    80005b38:	9726                	add	a4,a4,s1
    80005b3a:	01074703          	lbu	a4,16(a4)
    80005b3e:	e321                	bnez	a4,80005b7e <virtio_disk_intr+0x9c>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005b40:	0789                	addi	a5,a5,2
    80005b42:	0792                	slli	a5,a5,0x4
    80005b44:	97a6                	add	a5,a5,s1
    80005b46:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80005b48:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005b4c:	d3afc0ef          	jal	80002086 <wakeup>

    disk.used_idx += 1;
    80005b50:	0204d783          	lhu	a5,32(s1)
    80005b54:	2785                	addiw	a5,a5,1
    80005b56:	17c2                	slli	a5,a5,0x30
    80005b58:	93c1                	srli	a5,a5,0x30
    80005b5a:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80005b5e:	6898                	ld	a4,16(s1)
    80005b60:	00275703          	lhu	a4,2(a4)
    80005b64:	faf71ee3          	bne	a4,a5,80005b20 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005b68:	0001e517          	auipc	a0,0x1e
    80005b6c:	45850513          	addi	a0,a0,1112 # 80023fc0 <disk+0x128>
    80005b70:	8f6fb0ef          	jal	80000c66 <release>
}
    80005b74:	60e2                	ld	ra,24(sp)
    80005b76:	6442                	ld	s0,16(sp)
    80005b78:	64a2                	ld	s1,8(sp)
    80005b7a:	6105                	addi	sp,sp,32
    80005b7c:	8082                	ret
      panic("virtio_disk_intr status");
    80005b7e:	00002517          	auipc	a0,0x2
    80005b82:	bba50513          	addi	a0,a0,-1094 # 80007738 <etext+0x738>
    80005b86:	c5bfa0ef          	jal	800007e0 <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	12000073          	sfence.vma
    800060a0:	18051073          	csrw	satp,a0
    800060a4:	12000073          	sfence.vma
    800060a8:	02000537          	lui	a0,0x2000
    800060ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060ae:	0536                	slli	a0,a0,0xd
    800060b0:	02853083          	ld	ra,40(a0)
    800060b4:	03053103          	ld	sp,48(a0)
    800060b8:	03853183          	ld	gp,56(a0)
    800060bc:	04053203          	ld	tp,64(a0)
    800060c0:	04853283          	ld	t0,72(a0)
    800060c4:	05053303          	ld	t1,80(a0)
    800060c8:	05853383          	ld	t2,88(a0)
    800060cc:	7120                	ld	s0,96(a0)
    800060ce:	7524                	ld	s1,104(a0)
    800060d0:	7d2c                	ld	a1,120(a0)
    800060d2:	6150                	ld	a2,128(a0)
    800060d4:	6554                	ld	a3,136(a0)
    800060d6:	6958                	ld	a4,144(a0)
    800060d8:	6d5c                	ld	a5,152(a0)
    800060da:	0a053803          	ld	a6,160(a0)
    800060de:	0a853883          	ld	a7,168(a0)
    800060e2:	0b053903          	ld	s2,176(a0)
    800060e6:	0b853983          	ld	s3,184(a0)
    800060ea:	0c053a03          	ld	s4,192(a0)
    800060ee:	0c853a83          	ld	s5,200(a0)
    800060f2:	0d053b03          	ld	s6,208(a0)
    800060f6:	0d853b83          	ld	s7,216(a0)
    800060fa:	0e053c03          	ld	s8,224(a0)
    800060fe:	0e853c83          	ld	s9,232(a0)
    80006102:	0f053d03          	ld	s10,240(a0)
    80006106:	0f853d83          	ld	s11,248(a0)
    8000610a:	10053e03          	ld	t3,256(a0)
    8000610e:	10853e83          	ld	t4,264(a0)
    80006112:	11053f03          	ld	t5,272(a0)
    80006116:	11853f83          	ld	t6,280(a0)
    8000611a:	7928                	ld	a0,112(a0)
    8000611c:	10200073          	sret
	...
