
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
    80000004:	1c813103          	ld	sp,456(sp) # 8000a1c8 <_GLOBAL_OFFSET_TABLE_+0x8>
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
    8000006e:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffdb0c7>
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
    80000112:	17e020ef          	jal	80002290 <either_copyin>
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
    80000190:	08450513          	addi	a0,a0,132 # 80012210 <cons>
    80000194:	23b000ef          	jal	80000bce <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    80000198:	00012497          	auipc	s1,0x12
    8000019c:	07848493          	addi	s1,s1,120 # 80012210 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001a0:	00012917          	auipc	s2,0x12
    800001a4:	10890913          	addi	s2,s2,264 # 800122a8 <cons+0x98>
  while(n > 0){
    800001a8:	0b305d63          	blez	s3,80000262 <consoleread+0xf4>
    while(cons.r == cons.w){
    800001ac:	0984a783          	lw	a5,152(s1)
    800001b0:	09c4a703          	lw	a4,156(s1)
    800001b4:	0af71263          	bne	a4,a5,80000258 <consoleread+0xea>
      if(killed(myproc())){
    800001b8:	716010ef          	jal	800018ce <myproc>
    800001bc:	767010ef          	jal	80002122 <killed>
    800001c0:	e12d                	bnez	a0,80000222 <consoleread+0xb4>
      sleep(&cons.r, &cons.lock);
    800001c2:	85a6                	mv	a1,s1
    800001c4:	854a                	mv	a0,s2
    800001c6:	525010ef          	jal	80001eea <sleep>
    while(cons.r == cons.w){
    800001ca:	0984a783          	lw	a5,152(s1)
    800001ce:	09c4a703          	lw	a4,156(s1)
    800001d2:	fef703e3          	beq	a4,a5,800001b8 <consoleread+0x4a>
    800001d6:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001d8:	00012717          	auipc	a4,0x12
    800001dc:	03870713          	addi	a4,a4,56 # 80012210 <cons>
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
    8000020a:	03c020ef          	jal	80002246 <either_copyout>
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
    80000226:	fee50513          	addi	a0,a0,-18 # 80012210 <cons>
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
    80000250:	04f72e23          	sw	a5,92(a4) # 800122a8 <cons+0x98>
    80000254:	6be2                	ld	s7,24(sp)
    80000256:	a031                	j	80000262 <consoleread+0xf4>
    80000258:	ec5e                	sd	s7,24(sp)
    8000025a:	bfbd                	j	800001d8 <consoleread+0x6a>
    8000025c:	6be2                	ld	s7,24(sp)
    8000025e:	a011                	j	80000262 <consoleread+0xf4>
    80000260:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    80000262:	00012517          	auipc	a0,0x12
    80000266:	fae50513          	addi	a0,a0,-82 # 80012210 <cons>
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
    800002ba:	f5a50513          	addi	a0,a0,-166 # 80012210 <cons>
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
    800002d8:	002020ef          	jal	800022da <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800002dc:	00012517          	auipc	a0,0x12
    800002e0:	f3450513          	addi	a0,a0,-204 # 80012210 <cons>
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
    800002fe:	f1670713          	addi	a4,a4,-234 # 80012210 <cons>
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
    80000324:	ef078793          	addi	a5,a5,-272 # 80012210 <cons>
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
    80000352:	f5a7a783          	lw	a5,-166(a5) # 800122a8 <cons+0x98>
    80000356:	9f1d                	subw	a4,a4,a5
    80000358:	08000793          	li	a5,128
    8000035c:	f8f710e3          	bne	a4,a5,800002dc <consoleintr+0x32>
    80000360:	a07d                	j	8000040e <consoleintr+0x164>
    80000362:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    80000364:	00012717          	auipc	a4,0x12
    80000368:	eac70713          	addi	a4,a4,-340 # 80012210 <cons>
    8000036c:	0a072783          	lw	a5,160(a4)
    80000370:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000374:	00012497          	auipc	s1,0x12
    80000378:	e9c48493          	addi	s1,s1,-356 # 80012210 <cons>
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
    800003ba:	e5a70713          	addi	a4,a4,-422 # 80012210 <cons>
    800003be:	0a072783          	lw	a5,160(a4)
    800003c2:	09c72703          	lw	a4,156(a4)
    800003c6:	f0f70be3          	beq	a4,a5,800002dc <consoleintr+0x32>
      cons.e--;
    800003ca:	37fd                	addiw	a5,a5,-1
    800003cc:	00012717          	auipc	a4,0x12
    800003d0:	eef72223          	sw	a5,-284(a4) # 800122b0 <cons+0xa0>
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
    800003ee:	e2678793          	addi	a5,a5,-474 # 80012210 <cons>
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
    80000412:	e8c7af23          	sw	a2,-354(a5) # 800122ac <cons+0x9c>
        wakeup(&cons.r);
    80000416:	00012517          	auipc	a0,0x12
    8000041a:	e9250513          	addi	a0,a0,-366 # 800122a8 <cons+0x98>
    8000041e:	319010ef          	jal	80001f36 <wakeup>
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
    80000438:	ddc50513          	addi	a0,a0,-548 # 80012210 <cons>
    8000043c:	712000ef          	jal	80000b4e <initlock>

  uartinit();
    80000440:	400000ef          	jal	80000840 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000444:	00022797          	auipc	a5,0x22
    80000448:	15c78793          	addi	a5,a5,348 # 800225a0 <devsw>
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
    8000051c:	ccc7a783          	lw	a5,-820(a5) # 8000a1e4 <panicking>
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
    80000564:	d5850513          	addi	a0,a0,-680 # 800122b8 <pr>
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
    800007c0:	a287a783          	lw	a5,-1496(a5) # 8000a1e4 <panicking>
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
    800007d6:	ae650513          	addi	a0,a0,-1306 # 800122b8 <pr>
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
    800007f4:	9f27aa23          	sw	s2,-1548(a5) # 8000a1e4 <panicking>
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
    80000816:	9d27a723          	sw	s2,-1586(a5) # 8000a1e0 <panicked>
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
    80000830:	a8c50513          	addi	a0,a0,-1396 # 800122b8 <pr>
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
    80000888:	a4c50513          	addi	a0,a0,-1460 # 800122d0 <tx_lock>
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
    800008ac:	a2850513          	addi	a0,a0,-1496 # 800122d0 <tx_lock>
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
    800008ca:	92648493          	addi	s1,s1,-1754 # 8000a1ec <tx_busy>
      // wait for a UART transmit-complete interrupt
      // to set tx_busy to 0.
      sleep(&tx_chan, &tx_lock);
    800008ce:	00012997          	auipc	s3,0x12
    800008d2:	a0298993          	addi	s3,s3,-1534 # 800122d0 <tx_lock>
    800008d6:	0000a917          	auipc	s2,0xa
    800008da:	91290913          	addi	s2,s2,-1774 # 8000a1e8 <tx_chan>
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
    800008ea:	600010ef          	jal	80001eea <sleep>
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
    80000918:	9bc50513          	addi	a0,a0,-1604 # 800122d0 <tx_lock>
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
    8000093c:	8ac7a783          	lw	a5,-1876(a5) # 8000a1e4 <panicking>
    80000940:	cf95                	beqz	a5,8000097c <uartputc_sync+0x50>
    push_off();

  if(panicked){
    80000942:	0000a797          	auipc	a5,0xa
    80000946:	89e7a783          	lw	a5,-1890(a5) # 8000a1e0 <panicked>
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
    8000096c:	87c7a783          	lw	a5,-1924(a5) # 8000a1e4 <panicking>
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
    800009c8:	90c50513          	addi	a0,a0,-1780 # 800122d0 <tx_lock>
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
    800009e4:	8f050513          	addi	a0,a0,-1808 # 800122d0 <tx_lock>
    800009e8:	27e000ef          	jal	80000c66 <release>

  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    800009ec:	54fd                	li	s1,-1
    800009ee:	a831                	j	80000a0a <uartintr+0x5a>
    tx_busy = 0;
    800009f0:	00009797          	auipc	a5,0x9
    800009f4:	7e07ae23          	sw	zero,2044(a5) # 8000a1ec <tx_busy>
    wakeup(&tx_chan);
    800009f8:	00009517          	auipc	a0,0x9
    800009fc:	7f050513          	addi	a0,a0,2032 # 8000a1e8 <tx_chan>
    80000a00:	536010ef          	jal	80001f36 <wakeup>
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
    80000a34:	d0878793          	addi	a5,a5,-760 # 80023738 <end>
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
    80000a50:	89c90913          	addi	s2,s2,-1892 # 800122e8 <kmem>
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
    80000ade:	80e50513          	addi	a0,a0,-2034 # 800122e8 <kmem>
    80000ae2:	06c000ef          	jal	80000b4e <initlock>
  freerange(end, (void*)PHYSTOP);
    80000ae6:	45c5                	li	a1,17
    80000ae8:	05ee                	slli	a1,a1,0x1b
    80000aea:	00023517          	auipc	a0,0x23
    80000aee:	c4e50513          	addi	a0,a0,-946 # 80023738 <end>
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
    80000b08:	00011497          	auipc	s1,0x11
    80000b0c:	7e048493          	addi	s1,s1,2016 # 800122e8 <kmem>
    80000b10:	8526                	mv	a0,s1
    80000b12:	0bc000ef          	jal	80000bce <acquire>
  r = kmem.freelist;
    80000b16:	6c84                	ld	s1,24(s1)
  if(r)
    80000b18:	c485                	beqz	s1,80000b40 <kalloc+0x42>
    kmem.freelist = r->next;
    80000b1a:	609c                	ld	a5,0(s1)
    80000b1c:	00011517          	auipc	a0,0x11
    80000b20:	7cc50513          	addi	a0,a0,1996 # 800122e8 <kmem>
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
    80000b40:	00011517          	auipc	a0,0x11
    80000b44:	7a850513          	addi	a0,a0,1960 # 800122e8 <kmem>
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
    80000d16:	0705                	addi	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffdb8c9>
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
    80000e4c:	3a870713          	addi	a4,a4,936 # 8000a1f0 <started>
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
    80000e72:	5a8010ef          	jal	8000241a <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000e76:	5c2040ef          	jal	80005438 <plicinithart>
  }

  scheduler();        
    80000e7a:	6d9000ef          	jal	80001d52 <scheduler>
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
    80000eba:	53c010ef          	jal	800023f6 <trapinit>
    trapinithart();  // install kernel trap vector
    80000ebe:	55c010ef          	jal	8000241a <trapinithart>
    plicinit();      // set up interrupt controller
    80000ec2:	55c040ef          	jal	8000541e <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000ec6:	572040ef          	jal	80005438 <plicinithart>
    binit();         // buffer cache
    80000eca:	407010ef          	jal	80002ad0 <binit>
    iinit();         // inode table
    80000ece:	18c020ef          	jal	8000305a <iinit>
    fileinit();      // file table
    80000ed2:	07e030ef          	jal	80003f50 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000ed6:	652040ef          	jal	80005528 <virtio_disk_init>
    userinit();      // first user process
    80000eda:	4df000ef          	jal	80001bb8 <userinit>
    __sync_synchronize();
    80000ede:	0330000f          	fence	rw,rw
    started = 1;
    80000ee2:	4785                	li	a5,1
    80000ee4:	00009717          	auipc	a4,0x9
    80000ee8:	30f72623          	sw	a5,780(a4) # 8000a1f0 <started>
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
    80000efc:	3007b783          	ld	a5,768(a5) # 8000a1f8 <kernel_pagetable>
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
    80000f6a:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffdb8bf>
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
    80001188:	06a7ba23          	sd	a0,116(a5) # 8000a1f8 <kernel_pagetable>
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
    8000176e:	fce48493          	addi	s1,s1,-50 # 80012738 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    80001772:	8b26                	mv	s6,s1
    80001774:	ff4df937          	lui	s2,0xff4df
    80001778:	9bd90913          	addi	s2,s2,-1603 # ffffffffff4de9bd <end+0xffffffff7f4bb285>
    8000177c:	0936                	slli	s2,s2,0xd
    8000177e:	6f590913          	addi	s2,s2,1781
    80001782:	0936                	slli	s2,s2,0xd
    80001784:	bd390913          	addi	s2,s2,-1069
    80001788:	0932                	slli	s2,s2,0xc
    8000178a:	7a790913          	addi	s2,s2,1959
    8000178e:	040009b7          	lui	s3,0x4000
    80001792:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001794:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001796:	00017a97          	auipc	s5,0x17
    8000179a:	ba2a8a93          	addi	s5,s5,-1118 # 80018338 <tickslock>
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
    800017c4:	17048493          	addi	s1,s1,368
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
    8000180c:	b0050513          	addi	a0,a0,-1280 # 80012308 <pid_lock>
    80001810:	b3eff0ef          	jal	80000b4e <initlock>
  initlock(&wait_lock, "wait_lock");
    80001814:	00006597          	auipc	a1,0x6
    80001818:	95458593          	addi	a1,a1,-1708 # 80007168 <etext+0x168>
    8000181c:	00011517          	auipc	a0,0x11
    80001820:	b0450513          	addi	a0,a0,-1276 # 80012320 <wait_lock>
    80001824:	b2aff0ef          	jal	80000b4e <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001828:	00011497          	auipc	s1,0x11
    8000182c:	f1048493          	addi	s1,s1,-240 # 80012738 <proc>
      initlock(&p->lock, "proc");
    80001830:	00006b17          	auipc	s6,0x6
    80001834:	948b0b13          	addi	s6,s6,-1720 # 80007178 <etext+0x178>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    80001838:	8aa6                	mv	s5,s1
    8000183a:	ff4df937          	lui	s2,0xff4df
    8000183e:	9bd90913          	addi	s2,s2,-1603 # ffffffffff4de9bd <end+0xffffffff7f4bb285>
    80001842:	0936                	slli	s2,s2,0xd
    80001844:	6f590913          	addi	s2,s2,1781
    80001848:	0936                	slli	s2,s2,0xd
    8000184a:	bd390913          	addi	s2,s2,-1069
    8000184e:	0932                	slli	s2,s2,0xc
    80001850:	7a790913          	addi	s2,s2,1959
    80001854:	040009b7          	lui	s3,0x4000
    80001858:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    8000185a:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    8000185c:	00017a17          	auipc	s4,0x17
    80001860:	adca0a13          	addi	s4,s4,-1316 # 80018338 <tickslock>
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
    8000187a:	2785                	addiw	a5,a5,1 # fffffffffffff001 <end+0xffffffff7ffdb8c9>
    8000187c:	00d7979b          	slliw	a5,a5,0xd
    80001880:	40f987b3          	sub	a5,s3,a5
    80001884:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    80001886:	17048493          	addi	s1,s1,368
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
    800018c2:	a7a50513          	addi	a0,a0,-1414 # 80012338 <cpus>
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
    800018e6:	a2670713          	addi	a4,a4,-1498 # 80012308 <pid_lock>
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
    80001916:	89e7a783          	lw	a5,-1890(a5) # 8000a1b0 <first.1>
    8000191a:	cf8d                	beqz	a5,80001954 <forkret+0x56>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    8000191c:	4505                	li	a0,1
    8000191e:	3f9010ef          	jal	80003516 <fsinit>

    first = 0;
    80001922:	00009797          	auipc	a5,0x9
    80001926:	8807a723          	sw	zero,-1906(a5) # 8000a1b0 <first.1>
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
    80001942:	50f020ef          	jal	80004650 <kexec>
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
    80001954:	2df000ef          	jal	80002432 <prepare_return>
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
    800019a6:	96690913          	addi	s2,s2,-1690 # 80012308 <pid_lock>
    800019aa:	854a                	mv	a0,s2
    800019ac:	a22ff0ef          	jal	80000bce <acquire>
  pid = nextpid;
    800019b0:	00009797          	auipc	a5,0x9
    800019b4:	80478793          	addi	a5,a5,-2044 # 8000a1b4 <nextpid>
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

00000000800019d4 <proc_pagetable>:
{
    800019d4:	1101                	addi	sp,sp,-32
    800019d6:	ec06                	sd	ra,24(sp)
    800019d8:	e822                	sd	s0,16(sp)
    800019da:	e426                	sd	s1,8(sp)
    800019dc:	e04a                	sd	s2,0(sp)
    800019de:	1000                	addi	s0,sp,32
    800019e0:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    800019e2:	fb2ff0ef          	jal	80001194 <uvmcreate>
    800019e6:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800019e8:	cd05                	beqz	a0,80001a20 <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    800019ea:	4729                	li	a4,10
    800019ec:	00004697          	auipc	a3,0x4
    800019f0:	61468693          	addi	a3,a3,1556 # 80006000 <_trampoline>
    800019f4:	6605                	lui	a2,0x1
    800019f6:	040005b7          	lui	a1,0x4000
    800019fa:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    800019fc:	05b2                	slli	a1,a1,0xc
    800019fe:	df0ff0ef          	jal	80000fee <mappages>
    80001a02:	02054663          	bltz	a0,80001a2e <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001a06:	4719                	li	a4,6
    80001a08:	05893683          	ld	a3,88(s2)
    80001a0c:	6605                	lui	a2,0x1
    80001a0e:	020005b7          	lui	a1,0x2000
    80001a12:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001a14:	05b6                	slli	a1,a1,0xd
    80001a16:	8526                	mv	a0,s1
    80001a18:	dd6ff0ef          	jal	80000fee <mappages>
    80001a1c:	00054f63          	bltz	a0,80001a3a <proc_pagetable+0x66>
}
    80001a20:	8526                	mv	a0,s1
    80001a22:	60e2                	ld	ra,24(sp)
    80001a24:	6442                	ld	s0,16(sp)
    80001a26:	64a2                	ld	s1,8(sp)
    80001a28:	6902                	ld	s2,0(sp)
    80001a2a:	6105                	addi	sp,sp,32
    80001a2c:	8082                	ret
    uvmfree(pagetable, 0);
    80001a2e:	4581                	li	a1,0
    80001a30:	8526                	mv	a0,s1
    80001a32:	95dff0ef          	jal	8000138e <uvmfree>
    return 0;
    80001a36:	4481                	li	s1,0
    80001a38:	b7e5                	j	80001a20 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001a3a:	4681                	li	a3,0
    80001a3c:	4605                	li	a2,1
    80001a3e:	040005b7          	lui	a1,0x4000
    80001a42:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a44:	05b2                	slli	a1,a1,0xc
    80001a46:	8526                	mv	a0,s1
    80001a48:	f72ff0ef          	jal	800011ba <uvmunmap>
    uvmfree(pagetable, 0);
    80001a4c:	4581                	li	a1,0
    80001a4e:	8526                	mv	a0,s1
    80001a50:	93fff0ef          	jal	8000138e <uvmfree>
    return 0;
    80001a54:	4481                	li	s1,0
    80001a56:	b7e9                	j	80001a20 <proc_pagetable+0x4c>

0000000080001a58 <proc_freepagetable>:
{
    80001a58:	1101                	addi	sp,sp,-32
    80001a5a:	ec06                	sd	ra,24(sp)
    80001a5c:	e822                	sd	s0,16(sp)
    80001a5e:	e426                	sd	s1,8(sp)
    80001a60:	e04a                	sd	s2,0(sp)
    80001a62:	1000                	addi	s0,sp,32
    80001a64:	84aa                	mv	s1,a0
    80001a66:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001a68:	4681                	li	a3,0
    80001a6a:	4605                	li	a2,1
    80001a6c:	040005b7          	lui	a1,0x4000
    80001a70:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a72:	05b2                	slli	a1,a1,0xc
    80001a74:	f46ff0ef          	jal	800011ba <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001a78:	4681                	li	a3,0
    80001a7a:	4605                	li	a2,1
    80001a7c:	020005b7          	lui	a1,0x2000
    80001a80:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001a82:	05b6                	slli	a1,a1,0xd
    80001a84:	8526                	mv	a0,s1
    80001a86:	f34ff0ef          	jal	800011ba <uvmunmap>
  uvmfree(pagetable, sz);
    80001a8a:	85ca                	mv	a1,s2
    80001a8c:	8526                	mv	a0,s1
    80001a8e:	901ff0ef          	jal	8000138e <uvmfree>
}
    80001a92:	60e2                	ld	ra,24(sp)
    80001a94:	6442                	ld	s0,16(sp)
    80001a96:	64a2                	ld	s1,8(sp)
    80001a98:	6902                	ld	s2,0(sp)
    80001a9a:	6105                	addi	sp,sp,32
    80001a9c:	8082                	ret

0000000080001a9e <freeproc>:
{
    80001a9e:	1101                	addi	sp,sp,-32
    80001aa0:	ec06                	sd	ra,24(sp)
    80001aa2:	e822                	sd	s0,16(sp)
    80001aa4:	e426                	sd	s1,8(sp)
    80001aa6:	1000                	addi	s0,sp,32
    80001aa8:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001aaa:	6d28                	ld	a0,88(a0)
    80001aac:	c119                	beqz	a0,80001ab2 <freeproc+0x14>
    kfree((void*)p->trapframe);
    80001aae:	f6ffe0ef          	jal	80000a1c <kfree>
  p->trapframe = 0;
    80001ab2:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001ab6:	68a8                	ld	a0,80(s1)
    80001ab8:	c501                	beqz	a0,80001ac0 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001aba:	64ac                	ld	a1,72(s1)
    80001abc:	f9dff0ef          	jal	80001a58 <proc_freepagetable>
  p->pagetable = 0;
    80001ac0:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001ac4:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001ac8:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80001acc:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80001ad0:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001ad4:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001ad8:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001adc:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001ae0:	0004ac23          	sw	zero,24(s1)
}
    80001ae4:	60e2                	ld	ra,24(sp)
    80001ae6:	6442                	ld	s0,16(sp)
    80001ae8:	64a2                	ld	s1,8(sp)
    80001aea:	6105                	addi	sp,sp,32
    80001aec:	8082                	ret

0000000080001aee <allocproc>:
{
    80001aee:	1101                	addi	sp,sp,-32
    80001af0:	ec06                	sd	ra,24(sp)
    80001af2:	e822                	sd	s0,16(sp)
    80001af4:	e426                	sd	s1,8(sp)
    80001af6:	e04a                	sd	s2,0(sp)
    80001af8:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001afa:	00011497          	auipc	s1,0x11
    80001afe:	c3e48493          	addi	s1,s1,-962 # 80012738 <proc>
    80001b02:	00017917          	auipc	s2,0x17
    80001b06:	83690913          	addi	s2,s2,-1994 # 80018338 <tickslock>
    acquire(&p->lock);
    80001b0a:	8526                	mv	a0,s1
    80001b0c:	8c2ff0ef          	jal	80000bce <acquire>
    if(p->state == UNUSED) {
    80001b10:	4c9c                	lw	a5,24(s1)
    80001b12:	cb91                	beqz	a5,80001b26 <allocproc+0x38>
      release(&p->lock);
    80001b14:	8526                	mv	a0,s1
    80001b16:	950ff0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001b1a:	17048493          	addi	s1,s1,368
    80001b1e:	ff2496e3          	bne	s1,s2,80001b0a <allocproc+0x1c>
  return 0;
    80001b22:	4481                	li	s1,0
    80001b24:	a09d                	j	80001b8a <allocproc+0x9c>
  p->pid = allocpid();
    80001b26:	e71ff0ef          	jal	80001996 <allocpid>
    80001b2a:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001b2c:	4785                	li	a5,1
    80001b2e:	cc9c                	sw	a5,24(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001b30:	fcffe0ef          	jal	80000afe <kalloc>
    80001b34:	892a                	mv	s2,a0
    80001b36:	eca8                	sd	a0,88(s1)
    80001b38:	c125                	beqz	a0,80001b98 <allocproc+0xaa>
  p->pagetable = proc_pagetable(p);
    80001b3a:	8526                	mv	a0,s1
    80001b3c:	e99ff0ef          	jal	800019d4 <proc_pagetable>
    80001b40:	892a                	mv	s2,a0
    80001b42:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001b44:	c135                	beqz	a0,80001ba8 <allocproc+0xba>
  memset(&p->context, 0, sizeof(p->context));
    80001b46:	07000613          	li	a2,112
    80001b4a:	4581                	li	a1,0
    80001b4c:	06048513          	addi	a0,s1,96
    80001b50:	952ff0ef          	jal	80000ca2 <memset>
  p->context.ra = (uint64)forkret;
    80001b54:	00000797          	auipc	a5,0x0
    80001b58:	daa78793          	addi	a5,a5,-598 # 800018fe <forkret>
    80001b5c:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001b5e:	60bc                	ld	a5,64(s1)
    80001b60:	6705                	lui	a4,0x1
    80001b62:	97ba                	add	a5,a5,a4
    80001b64:	f4bc                	sd	a5,104(s1)
  acquire(&tickslock);
    80001b66:	00016517          	auipc	a0,0x16
    80001b6a:	7d250513          	addi	a0,a0,2002 # 80018338 <tickslock>
    80001b6e:	860ff0ef          	jal	80000bce <acquire>
  p->ctime = ticks;
    80001b72:	00008797          	auipc	a5,0x8
    80001b76:	6967e783          	lwu	a5,1686(a5) # 8000a208 <ticks>
    80001b7a:	16f4b423          	sd	a5,360(s1)
  release(&tickslock);
    80001b7e:	00016517          	auipc	a0,0x16
    80001b82:	7ba50513          	addi	a0,a0,1978 # 80018338 <tickslock>
    80001b86:	8e0ff0ef          	jal	80000c66 <release>
}
    80001b8a:	8526                	mv	a0,s1
    80001b8c:	60e2                	ld	ra,24(sp)
    80001b8e:	6442                	ld	s0,16(sp)
    80001b90:	64a2                	ld	s1,8(sp)
    80001b92:	6902                	ld	s2,0(sp)
    80001b94:	6105                	addi	sp,sp,32
    80001b96:	8082                	ret
    freeproc(p);
    80001b98:	8526                	mv	a0,s1
    80001b9a:	f05ff0ef          	jal	80001a9e <freeproc>
    release(&p->lock);
    80001b9e:	8526                	mv	a0,s1
    80001ba0:	8c6ff0ef          	jal	80000c66 <release>
    return 0;
    80001ba4:	84ca                	mv	s1,s2
    80001ba6:	b7d5                	j	80001b8a <allocproc+0x9c>
    freeproc(p);
    80001ba8:	8526                	mv	a0,s1
    80001baa:	ef5ff0ef          	jal	80001a9e <freeproc>
    release(&p->lock);
    80001bae:	8526                	mv	a0,s1
    80001bb0:	8b6ff0ef          	jal	80000c66 <release>
    return 0;
    80001bb4:	84ca                	mv	s1,s2
    80001bb6:	bfd1                	j	80001b8a <allocproc+0x9c>

0000000080001bb8 <userinit>:
{
    80001bb8:	1101                	addi	sp,sp,-32
    80001bba:	ec06                	sd	ra,24(sp)
    80001bbc:	e822                	sd	s0,16(sp)
    80001bbe:	e426                	sd	s1,8(sp)
    80001bc0:	1000                	addi	s0,sp,32
  p = allocproc();
    80001bc2:	f2dff0ef          	jal	80001aee <allocproc>
    80001bc6:	84aa                	mv	s1,a0
  initproc = p;
    80001bc8:	00008797          	auipc	a5,0x8
    80001bcc:	62a7bc23          	sd	a0,1592(a5) # 8000a200 <initproc>
  p->cwd = namei("/");
    80001bd0:	00005517          	auipc	a0,0x5
    80001bd4:	5c050513          	addi	a0,a0,1472 # 80007190 <etext+0x190>
    80001bd8:	661010ef          	jal	80003a38 <namei>
    80001bdc:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001be0:	478d                	li	a5,3
    80001be2:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001be4:	8526                	mv	a0,s1
    80001be6:	880ff0ef          	jal	80000c66 <release>
}
    80001bea:	60e2                	ld	ra,24(sp)
    80001bec:	6442                	ld	s0,16(sp)
    80001bee:	64a2                	ld	s1,8(sp)
    80001bf0:	6105                	addi	sp,sp,32
    80001bf2:	8082                	ret

0000000080001bf4 <growproc>:
{
    80001bf4:	1101                	addi	sp,sp,-32
    80001bf6:	ec06                	sd	ra,24(sp)
    80001bf8:	e822                	sd	s0,16(sp)
    80001bfa:	e426                	sd	s1,8(sp)
    80001bfc:	e04a                	sd	s2,0(sp)
    80001bfe:	1000                	addi	s0,sp,32
    80001c00:	892a                	mv	s2,a0
  struct proc *p = myproc();
    80001c02:	ccdff0ef          	jal	800018ce <myproc>
    80001c06:	84aa                	mv	s1,a0
  sz = p->sz;
    80001c08:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001c0a:	01204c63          	bgtz	s2,80001c22 <growproc+0x2e>
  } else if(n < 0){
    80001c0e:	02094463          	bltz	s2,80001c36 <growproc+0x42>
  p->sz = sz;
    80001c12:	e4ac                	sd	a1,72(s1)
  return 0;
    80001c14:	4501                	li	a0,0
}
    80001c16:	60e2                	ld	ra,24(sp)
    80001c18:	6442                	ld	s0,16(sp)
    80001c1a:	64a2                	ld	s1,8(sp)
    80001c1c:	6902                	ld	s2,0(sp)
    80001c1e:	6105                	addi	sp,sp,32
    80001c20:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001c22:	4691                	li	a3,4
    80001c24:	00b90633          	add	a2,s2,a1
    80001c28:	6928                	ld	a0,80(a0)
    80001c2a:	e5eff0ef          	jal	80001288 <uvmalloc>
    80001c2e:	85aa                	mv	a1,a0
    80001c30:	f16d                	bnez	a0,80001c12 <growproc+0x1e>
      return -1;
    80001c32:	557d                	li	a0,-1
    80001c34:	b7cd                	j	80001c16 <growproc+0x22>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001c36:	00b90633          	add	a2,s2,a1
    80001c3a:	6928                	ld	a0,80(a0)
    80001c3c:	e08ff0ef          	jal	80001244 <uvmdealloc>
    80001c40:	85aa                	mv	a1,a0
    80001c42:	bfc1                	j	80001c12 <growproc+0x1e>

0000000080001c44 <kfork>:
{
    80001c44:	7139                	addi	sp,sp,-64
    80001c46:	fc06                	sd	ra,56(sp)
    80001c48:	f822                	sd	s0,48(sp)
    80001c4a:	f04a                	sd	s2,32(sp)
    80001c4c:	e456                	sd	s5,8(sp)
    80001c4e:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001c50:	c7fff0ef          	jal	800018ce <myproc>
    80001c54:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80001c56:	e99ff0ef          	jal	80001aee <allocproc>
    80001c5a:	0e050a63          	beqz	a0,80001d4e <kfork+0x10a>
    80001c5e:	e852                	sd	s4,16(sp)
    80001c60:	8a2a                	mv	s4,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001c62:	048ab603          	ld	a2,72(s5)
    80001c66:	692c                	ld	a1,80(a0)
    80001c68:	050ab503          	ld	a0,80(s5)
    80001c6c:	f54ff0ef          	jal	800013c0 <uvmcopy>
    80001c70:	04054a63          	bltz	a0,80001cc4 <kfork+0x80>
    80001c74:	f426                	sd	s1,40(sp)
    80001c76:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001c78:	048ab783          	ld	a5,72(s5)
    80001c7c:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001c80:	058ab683          	ld	a3,88(s5)
    80001c84:	87b6                	mv	a5,a3
    80001c86:	058a3703          	ld	a4,88(s4)
    80001c8a:	12068693          	addi	a3,a3,288
    80001c8e:	0007b803          	ld	a6,0(a5)
    80001c92:	6788                	ld	a0,8(a5)
    80001c94:	6b8c                	ld	a1,16(a5)
    80001c96:	6f90                	ld	a2,24(a5)
    80001c98:	01073023          	sd	a6,0(a4) # 1000 <_entry-0x7ffff000>
    80001c9c:	e708                	sd	a0,8(a4)
    80001c9e:	eb0c                	sd	a1,16(a4)
    80001ca0:	ef10                	sd	a2,24(a4)
    80001ca2:	02078793          	addi	a5,a5,32
    80001ca6:	02070713          	addi	a4,a4,32
    80001caa:	fed792e3          	bne	a5,a3,80001c8e <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001cae:	058a3783          	ld	a5,88(s4)
    80001cb2:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001cb6:	0d0a8493          	addi	s1,s5,208
    80001cba:	0d0a0913          	addi	s2,s4,208
    80001cbe:	150a8993          	addi	s3,s5,336
    80001cc2:	a831                	j	80001cde <kfork+0x9a>
    freeproc(np);
    80001cc4:	8552                	mv	a0,s4
    80001cc6:	dd9ff0ef          	jal	80001a9e <freeproc>
    release(&np->lock);
    80001cca:	8552                	mv	a0,s4
    80001ccc:	f9bfe0ef          	jal	80000c66 <release>
    return -1;
    80001cd0:	597d                	li	s2,-1
    80001cd2:	6a42                	ld	s4,16(sp)
    80001cd4:	a0b5                	j	80001d40 <kfork+0xfc>
  for(i = 0; i < NOFILE; i++)
    80001cd6:	04a1                	addi	s1,s1,8
    80001cd8:	0921                	addi	s2,s2,8
    80001cda:	01348963          	beq	s1,s3,80001cec <kfork+0xa8>
    if(p->ofile[i])
    80001cde:	6088                	ld	a0,0(s1)
    80001ce0:	d97d                	beqz	a0,80001cd6 <kfork+0x92>
      np->ofile[i] = filedup(p->ofile[i]);
    80001ce2:	30e020ef          	jal	80003ff0 <filedup>
    80001ce6:	00a93023          	sd	a0,0(s2)
    80001cea:	b7f5                	j	80001cd6 <kfork+0x92>
  np->cwd = idup(p->cwd);
    80001cec:	150ab503          	ld	a0,336(s5)
    80001cf0:	4fc010ef          	jal	800031ec <idup>
    80001cf4:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001cf8:	4641                	li	a2,16
    80001cfa:	158a8593          	addi	a1,s5,344
    80001cfe:	158a0513          	addi	a0,s4,344
    80001d02:	8deff0ef          	jal	80000de0 <safestrcpy>
  pid = np->pid;
    80001d06:	030a2903          	lw	s2,48(s4)
  release(&np->lock);
    80001d0a:	8552                	mv	a0,s4
    80001d0c:	f5bfe0ef          	jal	80000c66 <release>
  acquire(&wait_lock);
    80001d10:	00010497          	auipc	s1,0x10
    80001d14:	61048493          	addi	s1,s1,1552 # 80012320 <wait_lock>
    80001d18:	8526                	mv	a0,s1
    80001d1a:	eb5fe0ef          	jal	80000bce <acquire>
  np->parent = p;
    80001d1e:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001d22:	8526                	mv	a0,s1
    80001d24:	f43fe0ef          	jal	80000c66 <release>
  acquire(&np->lock);
    80001d28:	8552                	mv	a0,s4
    80001d2a:	ea5fe0ef          	jal	80000bce <acquire>
  np->state = RUNNABLE;
    80001d2e:	478d                	li	a5,3
    80001d30:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001d34:	8552                	mv	a0,s4
    80001d36:	f31fe0ef          	jal	80000c66 <release>
  return pid;
    80001d3a:	74a2                	ld	s1,40(sp)
    80001d3c:	69e2                	ld	s3,24(sp)
    80001d3e:	6a42                	ld	s4,16(sp)
}
    80001d40:	854a                	mv	a0,s2
    80001d42:	70e2                	ld	ra,56(sp)
    80001d44:	7442                	ld	s0,48(sp)
    80001d46:	7902                	ld	s2,32(sp)
    80001d48:	6aa2                	ld	s5,8(sp)
    80001d4a:	6121                	addi	sp,sp,64
    80001d4c:	8082                	ret
    return -1;
    80001d4e:	597d                	li	s2,-1
    80001d50:	bfc5                	j	80001d40 <kfork+0xfc>

0000000080001d52 <scheduler>:
{
    80001d52:	715d                	addi	sp,sp,-80
    80001d54:	e486                	sd	ra,72(sp)
    80001d56:	e0a2                	sd	s0,64(sp)
    80001d58:	fc26                	sd	s1,56(sp)
    80001d5a:	f84a                	sd	s2,48(sp)
    80001d5c:	f44e                	sd	s3,40(sp)
    80001d5e:	f052                	sd	s4,32(sp)
    80001d60:	ec56                	sd	s5,24(sp)
    80001d62:	e85a                	sd	s6,16(sp)
    80001d64:	e45e                	sd	s7,8(sp)
    80001d66:	e062                	sd	s8,0(sp)
    80001d68:	0880                	addi	s0,sp,80
    80001d6a:	8792                	mv	a5,tp
  int id = r_tp();
    80001d6c:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001d6e:	00779b13          	slli	s6,a5,0x7
    80001d72:	00010717          	auipc	a4,0x10
    80001d76:	59670713          	addi	a4,a4,1430 # 80012308 <pid_lock>
    80001d7a:	975a                	add	a4,a4,s6
    80001d7c:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001d80:	00010717          	auipc	a4,0x10
    80001d84:	5c070713          	addi	a4,a4,1472 # 80012340 <cpus+0x8>
    80001d88:	9b3a                	add	s6,s6,a4
        p->state = RUNNING;
    80001d8a:	4c11                	li	s8,4
        c->proc = p;
    80001d8c:	079e                	slli	a5,a5,0x7
    80001d8e:	00010a17          	auipc	s4,0x10
    80001d92:	57aa0a13          	addi	s4,s4,1402 # 80012308 <pid_lock>
    80001d96:	9a3e                	add	s4,s4,a5
        found = 1;
    80001d98:	4b85                	li	s7,1
    for(p = proc; p < &proc[NPROC]; p++) {
    80001d9a:	00016997          	auipc	s3,0x16
    80001d9e:	59e98993          	addi	s3,s3,1438 # 80018338 <tickslock>
    80001da2:	a83d                	j	80001de0 <scheduler+0x8e>
      release(&p->lock);
    80001da4:	8526                	mv	a0,s1
    80001da6:	ec1fe0ef          	jal	80000c66 <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001daa:	17048493          	addi	s1,s1,368
    80001dae:	03348563          	beq	s1,s3,80001dd8 <scheduler+0x86>
      acquire(&p->lock);
    80001db2:	8526                	mv	a0,s1
    80001db4:	e1bfe0ef          	jal	80000bce <acquire>
      if(p->state == RUNNABLE) {
    80001db8:	4c9c                	lw	a5,24(s1)
    80001dba:	ff2795e3          	bne	a5,s2,80001da4 <scheduler+0x52>
        p->state = RUNNING;
    80001dbe:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001dc2:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001dc6:	06048593          	addi	a1,s1,96
    80001dca:	855a                	mv	a0,s6
    80001dcc:	5c0000ef          	jal	8000238c <swtch>
        c->proc = 0;
    80001dd0:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001dd4:	8ade                	mv	s5,s7
    80001dd6:	b7f9                	j	80001da4 <scheduler+0x52>
    if(found == 0) {
    80001dd8:	000a9463          	bnez	s5,80001de0 <scheduler+0x8e>
      asm volatile("wfi");
    80001ddc:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001de0:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001de4:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001de8:	10079073          	csrw	sstatus,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001dec:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80001df0:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001df2:	10079073          	csrw	sstatus,a5
    int found = 0;
    80001df6:	4a81                	li	s5,0
    for(p = proc; p < &proc[NPROC]; p++) {
    80001df8:	00011497          	auipc	s1,0x11
    80001dfc:	94048493          	addi	s1,s1,-1728 # 80012738 <proc>
      if(p->state == RUNNABLE) {
    80001e00:	490d                	li	s2,3
    80001e02:	bf45                	j	80001db2 <scheduler+0x60>

0000000080001e04 <sched>:
{
    80001e04:	7179                	addi	sp,sp,-48
    80001e06:	f406                	sd	ra,40(sp)
    80001e08:	f022                	sd	s0,32(sp)
    80001e0a:	ec26                	sd	s1,24(sp)
    80001e0c:	e84a                	sd	s2,16(sp)
    80001e0e:	e44e                	sd	s3,8(sp)
    80001e10:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001e12:	abdff0ef          	jal	800018ce <myproc>
    80001e16:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001e18:	d4dfe0ef          	jal	80000b64 <holding>
    80001e1c:	c92d                	beqz	a0,80001e8e <sched+0x8a>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001e1e:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80001e20:	2781                	sext.w	a5,a5
    80001e22:	079e                	slli	a5,a5,0x7
    80001e24:	00010717          	auipc	a4,0x10
    80001e28:	4e470713          	addi	a4,a4,1252 # 80012308 <pid_lock>
    80001e2c:	97ba                	add	a5,a5,a4
    80001e2e:	0a87a703          	lw	a4,168(a5)
    80001e32:	4785                	li	a5,1
    80001e34:	06f71363          	bne	a4,a5,80001e9a <sched+0x96>
  if(p->state == RUNNING)
    80001e38:	4c98                	lw	a4,24(s1)
    80001e3a:	4791                	li	a5,4
    80001e3c:	06f70563          	beq	a4,a5,80001ea6 <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001e40:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001e44:	8b89                	andi	a5,a5,2
  if(intr_get())
    80001e46:	e7b5                	bnez	a5,80001eb2 <sched+0xae>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001e48:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001e4a:	00010917          	auipc	s2,0x10
    80001e4e:	4be90913          	addi	s2,s2,1214 # 80012308 <pid_lock>
    80001e52:	2781                	sext.w	a5,a5
    80001e54:	079e                	slli	a5,a5,0x7
    80001e56:	97ca                	add	a5,a5,s2
    80001e58:	0ac7a983          	lw	s3,172(a5)
    80001e5c:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001e5e:	2781                	sext.w	a5,a5
    80001e60:	079e                	slli	a5,a5,0x7
    80001e62:	00010597          	auipc	a1,0x10
    80001e66:	4de58593          	addi	a1,a1,1246 # 80012340 <cpus+0x8>
    80001e6a:	95be                	add	a1,a1,a5
    80001e6c:	06048513          	addi	a0,s1,96
    80001e70:	51c000ef          	jal	8000238c <swtch>
    80001e74:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001e76:	2781                	sext.w	a5,a5
    80001e78:	079e                	slli	a5,a5,0x7
    80001e7a:	993e                	add	s2,s2,a5
    80001e7c:	0b392623          	sw	s3,172(s2)
}
    80001e80:	70a2                	ld	ra,40(sp)
    80001e82:	7402                	ld	s0,32(sp)
    80001e84:	64e2                	ld	s1,24(sp)
    80001e86:	6942                	ld	s2,16(sp)
    80001e88:	69a2                	ld	s3,8(sp)
    80001e8a:	6145                	addi	sp,sp,48
    80001e8c:	8082                	ret
    panic("sched p->lock");
    80001e8e:	00005517          	auipc	a0,0x5
    80001e92:	30a50513          	addi	a0,a0,778 # 80007198 <etext+0x198>
    80001e96:	94bfe0ef          	jal	800007e0 <panic>
    panic("sched locks");
    80001e9a:	00005517          	auipc	a0,0x5
    80001e9e:	30e50513          	addi	a0,a0,782 # 800071a8 <etext+0x1a8>
    80001ea2:	93ffe0ef          	jal	800007e0 <panic>
    panic("sched RUNNING");
    80001ea6:	00005517          	auipc	a0,0x5
    80001eaa:	31250513          	addi	a0,a0,786 # 800071b8 <etext+0x1b8>
    80001eae:	933fe0ef          	jal	800007e0 <panic>
    panic("sched interruptible");
    80001eb2:	00005517          	auipc	a0,0x5
    80001eb6:	31650513          	addi	a0,a0,790 # 800071c8 <etext+0x1c8>
    80001eba:	927fe0ef          	jal	800007e0 <panic>

0000000080001ebe <yield>:
{
    80001ebe:	1101                	addi	sp,sp,-32
    80001ec0:	ec06                	sd	ra,24(sp)
    80001ec2:	e822                	sd	s0,16(sp)
    80001ec4:	e426                	sd	s1,8(sp)
    80001ec6:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001ec8:	a07ff0ef          	jal	800018ce <myproc>
    80001ecc:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001ece:	d01fe0ef          	jal	80000bce <acquire>
  p->state = RUNNABLE;
    80001ed2:	478d                	li	a5,3
    80001ed4:	cc9c                	sw	a5,24(s1)
  sched();
    80001ed6:	f2fff0ef          	jal	80001e04 <sched>
  release(&p->lock);
    80001eda:	8526                	mv	a0,s1
    80001edc:	d8bfe0ef          	jal	80000c66 <release>
}
    80001ee0:	60e2                	ld	ra,24(sp)
    80001ee2:	6442                	ld	s0,16(sp)
    80001ee4:	64a2                	ld	s1,8(sp)
    80001ee6:	6105                	addi	sp,sp,32
    80001ee8:	8082                	ret

0000000080001eea <sleep>:

// Sleep on channel chan, releasing condition lock lk.
// Re-acquires lk when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    80001eea:	7179                	addi	sp,sp,-48
    80001eec:	f406                	sd	ra,40(sp)
    80001eee:	f022                	sd	s0,32(sp)
    80001ef0:	ec26                	sd	s1,24(sp)
    80001ef2:	e84a                	sd	s2,16(sp)
    80001ef4:	e44e                	sd	s3,8(sp)
    80001ef6:	1800                	addi	s0,sp,48
    80001ef8:	89aa                	mv	s3,a0
    80001efa:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80001efc:	9d3ff0ef          	jal	800018ce <myproc>
    80001f00:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    80001f02:	ccdfe0ef          	jal	80000bce <acquire>
  release(lk);
    80001f06:	854a                	mv	a0,s2
    80001f08:	d5ffe0ef          	jal	80000c66 <release>

  // Go to sleep.
  p->chan = chan;
    80001f0c:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80001f10:	4789                	li	a5,2
    80001f12:	cc9c                	sw	a5,24(s1)

  sched();
    80001f14:	ef1ff0ef          	jal	80001e04 <sched>

  // Tidy up.
  p->chan = 0;
    80001f18:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    80001f1c:	8526                	mv	a0,s1
    80001f1e:	d49fe0ef          	jal	80000c66 <release>
  acquire(lk);
    80001f22:	854a                	mv	a0,s2
    80001f24:	cabfe0ef          	jal	80000bce <acquire>
}
    80001f28:	70a2                	ld	ra,40(sp)
    80001f2a:	7402                	ld	s0,32(sp)
    80001f2c:	64e2                	ld	s1,24(sp)
    80001f2e:	6942                	ld	s2,16(sp)
    80001f30:	69a2                	ld	s3,8(sp)
    80001f32:	6145                	addi	sp,sp,48
    80001f34:	8082                	ret

0000000080001f36 <wakeup>:

// Wake up all processes sleeping on channel chan.
// Caller should hold the condition lock.
void
wakeup(void *chan)
{
    80001f36:	7139                	addi	sp,sp,-64
    80001f38:	fc06                	sd	ra,56(sp)
    80001f3a:	f822                	sd	s0,48(sp)
    80001f3c:	f426                	sd	s1,40(sp)
    80001f3e:	f04a                	sd	s2,32(sp)
    80001f40:	ec4e                	sd	s3,24(sp)
    80001f42:	e852                	sd	s4,16(sp)
    80001f44:	e456                	sd	s5,8(sp)
    80001f46:	0080                	addi	s0,sp,64
    80001f48:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    80001f4a:	00010497          	auipc	s1,0x10
    80001f4e:	7ee48493          	addi	s1,s1,2030 # 80012738 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    80001f52:	4989                	li	s3,2
        p->state = RUNNABLE;
    80001f54:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    80001f56:	00016917          	auipc	s2,0x16
    80001f5a:	3e290913          	addi	s2,s2,994 # 80018338 <tickslock>
    80001f5e:	a801                	j	80001f6e <wakeup+0x38>
      }
      release(&p->lock);
    80001f60:	8526                	mv	a0,s1
    80001f62:	d05fe0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001f66:	17048493          	addi	s1,s1,368
    80001f6a:	03248263          	beq	s1,s2,80001f8e <wakeup+0x58>
    if(p != myproc()){
    80001f6e:	961ff0ef          	jal	800018ce <myproc>
    80001f72:	fea48ae3          	beq	s1,a0,80001f66 <wakeup+0x30>
      acquire(&p->lock);
    80001f76:	8526                	mv	a0,s1
    80001f78:	c57fe0ef          	jal	80000bce <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    80001f7c:	4c9c                	lw	a5,24(s1)
    80001f7e:	ff3791e3          	bne	a5,s3,80001f60 <wakeup+0x2a>
    80001f82:	709c                	ld	a5,32(s1)
    80001f84:	fd479ee3          	bne	a5,s4,80001f60 <wakeup+0x2a>
        p->state = RUNNABLE;
    80001f88:	0154ac23          	sw	s5,24(s1)
    80001f8c:	bfd1                	j	80001f60 <wakeup+0x2a>
    }
  }
}
    80001f8e:	70e2                	ld	ra,56(sp)
    80001f90:	7442                	ld	s0,48(sp)
    80001f92:	74a2                	ld	s1,40(sp)
    80001f94:	7902                	ld	s2,32(sp)
    80001f96:	69e2                	ld	s3,24(sp)
    80001f98:	6a42                	ld	s4,16(sp)
    80001f9a:	6aa2                	ld	s5,8(sp)
    80001f9c:	6121                	addi	sp,sp,64
    80001f9e:	8082                	ret

0000000080001fa0 <reparent>:
{
    80001fa0:	7179                	addi	sp,sp,-48
    80001fa2:	f406                	sd	ra,40(sp)
    80001fa4:	f022                	sd	s0,32(sp)
    80001fa6:	ec26                	sd	s1,24(sp)
    80001fa8:	e84a                	sd	s2,16(sp)
    80001faa:	e44e                	sd	s3,8(sp)
    80001fac:	e052                	sd	s4,0(sp)
    80001fae:	1800                	addi	s0,sp,48
    80001fb0:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80001fb2:	00010497          	auipc	s1,0x10
    80001fb6:	78648493          	addi	s1,s1,1926 # 80012738 <proc>
      pp->parent = initproc;
    80001fba:	00008a17          	auipc	s4,0x8
    80001fbe:	246a0a13          	addi	s4,s4,582 # 8000a200 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80001fc2:	00016997          	auipc	s3,0x16
    80001fc6:	37698993          	addi	s3,s3,886 # 80018338 <tickslock>
    80001fca:	a029                	j	80001fd4 <reparent+0x34>
    80001fcc:	17048493          	addi	s1,s1,368
    80001fd0:	01348b63          	beq	s1,s3,80001fe6 <reparent+0x46>
    if(pp->parent == p){
    80001fd4:	7c9c                	ld	a5,56(s1)
    80001fd6:	ff279be3          	bne	a5,s2,80001fcc <reparent+0x2c>
      pp->parent = initproc;
    80001fda:	000a3503          	ld	a0,0(s4)
    80001fde:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    80001fe0:	f57ff0ef          	jal	80001f36 <wakeup>
    80001fe4:	b7e5                	j	80001fcc <reparent+0x2c>
}
    80001fe6:	70a2                	ld	ra,40(sp)
    80001fe8:	7402                	ld	s0,32(sp)
    80001fea:	64e2                	ld	s1,24(sp)
    80001fec:	6942                	ld	s2,16(sp)
    80001fee:	69a2                	ld	s3,8(sp)
    80001ff0:	6a02                	ld	s4,0(sp)
    80001ff2:	6145                	addi	sp,sp,48
    80001ff4:	8082                	ret

0000000080001ff6 <kexit>:
{
    80001ff6:	7179                	addi	sp,sp,-48
    80001ff8:	f406                	sd	ra,40(sp)
    80001ffa:	f022                	sd	s0,32(sp)
    80001ffc:	ec26                	sd	s1,24(sp)
    80001ffe:	e84a                	sd	s2,16(sp)
    80002000:	e44e                	sd	s3,8(sp)
    80002002:	e052                	sd	s4,0(sp)
    80002004:	1800                	addi	s0,sp,48
    80002006:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80002008:	8c7ff0ef          	jal	800018ce <myproc>
    8000200c:	89aa                	mv	s3,a0
  if(p == initproc)
    8000200e:	00008797          	auipc	a5,0x8
    80002012:	1f27b783          	ld	a5,498(a5) # 8000a200 <initproc>
    80002016:	0d050493          	addi	s1,a0,208
    8000201a:	15050913          	addi	s2,a0,336
    8000201e:	00a79f63          	bne	a5,a0,8000203c <kexit+0x46>
    panic("init exiting");
    80002022:	00005517          	auipc	a0,0x5
    80002026:	1be50513          	addi	a0,a0,446 # 800071e0 <etext+0x1e0>
    8000202a:	fb6fe0ef          	jal	800007e0 <panic>
      fileclose(f);
    8000202e:	008020ef          	jal	80004036 <fileclose>
      p->ofile[fd] = 0;
    80002032:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    80002036:	04a1                	addi	s1,s1,8
    80002038:	01248563          	beq	s1,s2,80002042 <kexit+0x4c>
    if(p->ofile[fd]){
    8000203c:	6088                	ld	a0,0(s1)
    8000203e:	f965                	bnez	a0,8000202e <kexit+0x38>
    80002040:	bfdd                	j	80002036 <kexit+0x40>
  begin_op();
    80002042:	3cb010ef          	jal	80003c0c <begin_op>
  iput(p->cwd);
    80002046:	1509b503          	ld	a0,336(s3)
    8000204a:	35a010ef          	jal	800033a4 <iput>
  end_op();
    8000204e:	429010ef          	jal	80003c76 <end_op>
  p->cwd = 0;
    80002052:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80002056:	00010497          	auipc	s1,0x10
    8000205a:	2ca48493          	addi	s1,s1,714 # 80012320 <wait_lock>
    8000205e:	8526                	mv	a0,s1
    80002060:	b6ffe0ef          	jal	80000bce <acquire>
  reparent(p);
    80002064:	854e                	mv	a0,s3
    80002066:	f3bff0ef          	jal	80001fa0 <reparent>
  wakeup(p->parent);
    8000206a:	0389b503          	ld	a0,56(s3)
    8000206e:	ec9ff0ef          	jal	80001f36 <wakeup>
  acquire(&p->lock);
    80002072:	854e                	mv	a0,s3
    80002074:	b5bfe0ef          	jal	80000bce <acquire>
  p->xstate = status;
    80002078:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    8000207c:	4795                	li	a5,5
    8000207e:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    80002082:	8526                	mv	a0,s1
    80002084:	be3fe0ef          	jal	80000c66 <release>
  sched();
    80002088:	d7dff0ef          	jal	80001e04 <sched>
  panic("zombie exit");
    8000208c:	00005517          	auipc	a0,0x5
    80002090:	16450513          	addi	a0,a0,356 # 800071f0 <etext+0x1f0>
    80002094:	f4cfe0ef          	jal	800007e0 <panic>

0000000080002098 <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    80002098:	7179                	addi	sp,sp,-48
    8000209a:	f406                	sd	ra,40(sp)
    8000209c:	f022                	sd	s0,32(sp)
    8000209e:	ec26                	sd	s1,24(sp)
    800020a0:	e84a                	sd	s2,16(sp)
    800020a2:	e44e                	sd	s3,8(sp)
    800020a4:	1800                	addi	s0,sp,48
    800020a6:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    800020a8:	00010497          	auipc	s1,0x10
    800020ac:	69048493          	addi	s1,s1,1680 # 80012738 <proc>
    800020b0:	00016997          	auipc	s3,0x16
    800020b4:	28898993          	addi	s3,s3,648 # 80018338 <tickslock>
    acquire(&p->lock);
    800020b8:	8526                	mv	a0,s1
    800020ba:	b15fe0ef          	jal	80000bce <acquire>
    if(p->pid == pid){
    800020be:	589c                	lw	a5,48(s1)
    800020c0:	01278b63          	beq	a5,s2,800020d6 <kkill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800020c4:	8526                	mv	a0,s1
    800020c6:	ba1fe0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    800020ca:	17048493          	addi	s1,s1,368
    800020ce:	ff3495e3          	bne	s1,s3,800020b8 <kkill+0x20>
  }
  return -1;
    800020d2:	557d                	li	a0,-1
    800020d4:	a819                	j	800020ea <kkill+0x52>
      p->killed = 1;
    800020d6:	4785                	li	a5,1
    800020d8:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    800020da:	4c98                	lw	a4,24(s1)
    800020dc:	4789                	li	a5,2
    800020de:	00f70d63          	beq	a4,a5,800020f8 <kkill+0x60>
      release(&p->lock);
    800020e2:	8526                	mv	a0,s1
    800020e4:	b83fe0ef          	jal	80000c66 <release>
      return 0;
    800020e8:	4501                	li	a0,0
}
    800020ea:	70a2                	ld	ra,40(sp)
    800020ec:	7402                	ld	s0,32(sp)
    800020ee:	64e2                	ld	s1,24(sp)
    800020f0:	6942                	ld	s2,16(sp)
    800020f2:	69a2                	ld	s3,8(sp)
    800020f4:	6145                	addi	sp,sp,48
    800020f6:	8082                	ret
        p->state = RUNNABLE;
    800020f8:	478d                	li	a5,3
    800020fa:	cc9c                	sw	a5,24(s1)
    800020fc:	b7dd                	j	800020e2 <kkill+0x4a>

00000000800020fe <setkilled>:

void
setkilled(struct proc *p)
{
    800020fe:	1101                	addi	sp,sp,-32
    80002100:	ec06                	sd	ra,24(sp)
    80002102:	e822                	sd	s0,16(sp)
    80002104:	e426                	sd	s1,8(sp)
    80002106:	1000                	addi	s0,sp,32
    80002108:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000210a:	ac5fe0ef          	jal	80000bce <acquire>
  p->killed = 1;
    8000210e:	4785                	li	a5,1
    80002110:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    80002112:	8526                	mv	a0,s1
    80002114:	b53fe0ef          	jal	80000c66 <release>
}
    80002118:	60e2                	ld	ra,24(sp)
    8000211a:	6442                	ld	s0,16(sp)
    8000211c:	64a2                	ld	s1,8(sp)
    8000211e:	6105                	addi	sp,sp,32
    80002120:	8082                	ret

0000000080002122 <killed>:

int
killed(struct proc *p)
{
    80002122:	1101                	addi	sp,sp,-32
    80002124:	ec06                	sd	ra,24(sp)
    80002126:	e822                	sd	s0,16(sp)
    80002128:	e426                	sd	s1,8(sp)
    8000212a:	e04a                	sd	s2,0(sp)
    8000212c:	1000                	addi	s0,sp,32
    8000212e:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    80002130:	a9ffe0ef          	jal	80000bce <acquire>
  k = p->killed;
    80002134:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    80002138:	8526                	mv	a0,s1
    8000213a:	b2dfe0ef          	jal	80000c66 <release>
  return k;
}
    8000213e:	854a                	mv	a0,s2
    80002140:	60e2                	ld	ra,24(sp)
    80002142:	6442                	ld	s0,16(sp)
    80002144:	64a2                	ld	s1,8(sp)
    80002146:	6902                	ld	s2,0(sp)
    80002148:	6105                	addi	sp,sp,32
    8000214a:	8082                	ret

000000008000214c <kwait>:
{
    8000214c:	715d                	addi	sp,sp,-80
    8000214e:	e486                	sd	ra,72(sp)
    80002150:	e0a2                	sd	s0,64(sp)
    80002152:	fc26                	sd	s1,56(sp)
    80002154:	f84a                	sd	s2,48(sp)
    80002156:	f44e                	sd	s3,40(sp)
    80002158:	f052                	sd	s4,32(sp)
    8000215a:	ec56                	sd	s5,24(sp)
    8000215c:	e85a                	sd	s6,16(sp)
    8000215e:	e45e                	sd	s7,8(sp)
    80002160:	e062                	sd	s8,0(sp)
    80002162:	0880                	addi	s0,sp,80
    80002164:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    80002166:	f68ff0ef          	jal	800018ce <myproc>
    8000216a:	892a                	mv	s2,a0
  acquire(&wait_lock);
    8000216c:	00010517          	auipc	a0,0x10
    80002170:	1b450513          	addi	a0,a0,436 # 80012320 <wait_lock>
    80002174:	a5bfe0ef          	jal	80000bce <acquire>
    havekids = 0;
    80002178:	4b81                	li	s7,0
        if(pp->state == ZOMBIE){
    8000217a:	4a15                	li	s4,5
        havekids = 1;
    8000217c:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000217e:	00016997          	auipc	s3,0x16
    80002182:	1ba98993          	addi	s3,s3,442 # 80018338 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80002186:	00010c17          	auipc	s8,0x10
    8000218a:	19ac0c13          	addi	s8,s8,410 # 80012320 <wait_lock>
    8000218e:	a871                	j	8000222a <kwait+0xde>
          pid = pp->pid;
    80002190:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    80002194:	000b0c63          	beqz	s6,800021ac <kwait+0x60>
    80002198:	4691                	li	a3,4
    8000219a:	02c48613          	addi	a2,s1,44
    8000219e:	85da                	mv	a1,s6
    800021a0:	05093503          	ld	a0,80(s2)
    800021a4:	c3eff0ef          	jal	800015e2 <copyout>
    800021a8:	02054b63          	bltz	a0,800021de <kwait+0x92>
          freeproc(pp);
    800021ac:	8526                	mv	a0,s1
    800021ae:	8f1ff0ef          	jal	80001a9e <freeproc>
          release(&pp->lock);
    800021b2:	8526                	mv	a0,s1
    800021b4:	ab3fe0ef          	jal	80000c66 <release>
          release(&wait_lock);
    800021b8:	00010517          	auipc	a0,0x10
    800021bc:	16850513          	addi	a0,a0,360 # 80012320 <wait_lock>
    800021c0:	aa7fe0ef          	jal	80000c66 <release>
}
    800021c4:	854e                	mv	a0,s3
    800021c6:	60a6                	ld	ra,72(sp)
    800021c8:	6406                	ld	s0,64(sp)
    800021ca:	74e2                	ld	s1,56(sp)
    800021cc:	7942                	ld	s2,48(sp)
    800021ce:	79a2                	ld	s3,40(sp)
    800021d0:	7a02                	ld	s4,32(sp)
    800021d2:	6ae2                	ld	s5,24(sp)
    800021d4:	6b42                	ld	s6,16(sp)
    800021d6:	6ba2                	ld	s7,8(sp)
    800021d8:	6c02                	ld	s8,0(sp)
    800021da:	6161                	addi	sp,sp,80
    800021dc:	8082                	ret
            release(&pp->lock);
    800021de:	8526                	mv	a0,s1
    800021e0:	a87fe0ef          	jal	80000c66 <release>
            release(&wait_lock);
    800021e4:	00010517          	auipc	a0,0x10
    800021e8:	13c50513          	addi	a0,a0,316 # 80012320 <wait_lock>
    800021ec:	a7bfe0ef          	jal	80000c66 <release>
            return -1;
    800021f0:	59fd                	li	s3,-1
    800021f2:	bfc9                	j	800021c4 <kwait+0x78>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800021f4:	17048493          	addi	s1,s1,368
    800021f8:	03348063          	beq	s1,s3,80002218 <kwait+0xcc>
      if(pp->parent == p){
    800021fc:	7c9c                	ld	a5,56(s1)
    800021fe:	ff279be3          	bne	a5,s2,800021f4 <kwait+0xa8>
        acquire(&pp->lock);
    80002202:	8526                	mv	a0,s1
    80002204:	9cbfe0ef          	jal	80000bce <acquire>
        if(pp->state == ZOMBIE){
    80002208:	4c9c                	lw	a5,24(s1)
    8000220a:	f94783e3          	beq	a5,s4,80002190 <kwait+0x44>
        release(&pp->lock);
    8000220e:	8526                	mv	a0,s1
    80002210:	a57fe0ef          	jal	80000c66 <release>
        havekids = 1;
    80002214:	8756                	mv	a4,s5
    80002216:	bff9                	j	800021f4 <kwait+0xa8>
    if(!havekids || killed(p)){
    80002218:	cf19                	beqz	a4,80002236 <kwait+0xea>
    8000221a:	854a                	mv	a0,s2
    8000221c:	f07ff0ef          	jal	80002122 <killed>
    80002220:	e919                	bnez	a0,80002236 <kwait+0xea>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80002222:	85e2                	mv	a1,s8
    80002224:	854a                	mv	a0,s2
    80002226:	cc5ff0ef          	jal	80001eea <sleep>
    havekids = 0;
    8000222a:	875e                	mv	a4,s7
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000222c:	00010497          	auipc	s1,0x10
    80002230:	50c48493          	addi	s1,s1,1292 # 80012738 <proc>
    80002234:	b7e1                	j	800021fc <kwait+0xb0>
      release(&wait_lock);
    80002236:	00010517          	auipc	a0,0x10
    8000223a:	0ea50513          	addi	a0,a0,234 # 80012320 <wait_lock>
    8000223e:	a29fe0ef          	jal	80000c66 <release>
      return -1;
    80002242:	59fd                	li	s3,-1
    80002244:	b741                	j	800021c4 <kwait+0x78>

0000000080002246 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002246:	7179                	addi	sp,sp,-48
    80002248:	f406                	sd	ra,40(sp)
    8000224a:	f022                	sd	s0,32(sp)
    8000224c:	ec26                	sd	s1,24(sp)
    8000224e:	e84a                	sd	s2,16(sp)
    80002250:	e44e                	sd	s3,8(sp)
    80002252:	e052                	sd	s4,0(sp)
    80002254:	1800                	addi	s0,sp,48
    80002256:	84aa                	mv	s1,a0
    80002258:	892e                	mv	s2,a1
    8000225a:	89b2                	mv	s3,a2
    8000225c:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    8000225e:	e70ff0ef          	jal	800018ce <myproc>
  if(user_dst){
    80002262:	cc99                	beqz	s1,80002280 <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    80002264:	86d2                	mv	a3,s4
    80002266:	864e                	mv	a2,s3
    80002268:	85ca                	mv	a1,s2
    8000226a:	6928                	ld	a0,80(a0)
    8000226c:	b76ff0ef          	jal	800015e2 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002270:	70a2                	ld	ra,40(sp)
    80002272:	7402                	ld	s0,32(sp)
    80002274:	64e2                	ld	s1,24(sp)
    80002276:	6942                	ld	s2,16(sp)
    80002278:	69a2                	ld	s3,8(sp)
    8000227a:	6a02                	ld	s4,0(sp)
    8000227c:	6145                	addi	sp,sp,48
    8000227e:	8082                	ret
    memmove((char *)dst, src, len);
    80002280:	000a061b          	sext.w	a2,s4
    80002284:	85ce                	mv	a1,s3
    80002286:	854a                	mv	a0,s2
    80002288:	a77fe0ef          	jal	80000cfe <memmove>
    return 0;
    8000228c:	8526                	mv	a0,s1
    8000228e:	b7cd                	j	80002270 <either_copyout+0x2a>

0000000080002290 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80002290:	7179                	addi	sp,sp,-48
    80002292:	f406                	sd	ra,40(sp)
    80002294:	f022                	sd	s0,32(sp)
    80002296:	ec26                	sd	s1,24(sp)
    80002298:	e84a                	sd	s2,16(sp)
    8000229a:	e44e                	sd	s3,8(sp)
    8000229c:	e052                	sd	s4,0(sp)
    8000229e:	1800                	addi	s0,sp,48
    800022a0:	892a                	mv	s2,a0
    800022a2:	84ae                	mv	s1,a1
    800022a4:	89b2                	mv	s3,a2
    800022a6:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800022a8:	e26ff0ef          	jal	800018ce <myproc>
  if(user_src){
    800022ac:	cc99                	beqz	s1,800022ca <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    800022ae:	86d2                	mv	a3,s4
    800022b0:	864e                	mv	a2,s3
    800022b2:	85ca                	mv	a1,s2
    800022b4:	6928                	ld	a0,80(a0)
    800022b6:	c10ff0ef          	jal	800016c6 <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    800022ba:	70a2                	ld	ra,40(sp)
    800022bc:	7402                	ld	s0,32(sp)
    800022be:	64e2                	ld	s1,24(sp)
    800022c0:	6942                	ld	s2,16(sp)
    800022c2:	69a2                	ld	s3,8(sp)
    800022c4:	6a02                	ld	s4,0(sp)
    800022c6:	6145                	addi	sp,sp,48
    800022c8:	8082                	ret
    memmove(dst, (char*)src, len);
    800022ca:	000a061b          	sext.w	a2,s4
    800022ce:	85ce                	mv	a1,s3
    800022d0:	854a                	mv	a0,s2
    800022d2:	a2dfe0ef          	jal	80000cfe <memmove>
    return 0;
    800022d6:	8526                	mv	a0,s1
    800022d8:	b7cd                	j	800022ba <either_copyin+0x2a>

00000000800022da <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800022da:	715d                	addi	sp,sp,-80
    800022dc:	e486                	sd	ra,72(sp)
    800022de:	e0a2                	sd	s0,64(sp)
    800022e0:	fc26                	sd	s1,56(sp)
    800022e2:	f84a                	sd	s2,48(sp)
    800022e4:	f44e                	sd	s3,40(sp)
    800022e6:	f052                	sd	s4,32(sp)
    800022e8:	ec56                	sd	s5,24(sp)
    800022ea:	e85a                	sd	s6,16(sp)
    800022ec:	e45e                	sd	s7,8(sp)
    800022ee:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    800022f0:	00005517          	auipc	a0,0x5
    800022f4:	d8850513          	addi	a0,a0,-632 # 80007078 <etext+0x78>
    800022f8:	a02fe0ef          	jal	800004fa <printf>
#ifdef FCFS
  printf("PID\tState\tCTime\tName\t(FCFS Scheduler)\n");
#else
  printf("PID\tState\tCTime\tName\t(Round-Robin Scheduler)\n");
    800022fc:	00005517          	auipc	a0,0x5
    80002300:	f0c50513          	addi	a0,a0,-244 # 80007208 <etext+0x208>
    80002304:	9f6fe0ef          	jal	800004fa <printf>
#endif
  
  for(p = proc; p < &proc[NPROC]; p++){
    80002308:	00010497          	auipc	s1,0x10
    8000230c:	58848493          	addi	s1,s1,1416 # 80012890 <proc+0x158>
    80002310:	00016917          	auipc	s2,0x16
    80002314:	18090913          	addi	s2,s2,384 # 80018490 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002318:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    8000231a:	00005997          	auipc	s3,0x5
    8000231e:	ee698993          	addi	s3,s3,-282 # 80007200 <etext+0x200>
    printf("%d\t%s\t%ld\t%s", p->pid, state, p->ctime, p->name);
    80002322:	00005a97          	auipc	s5,0x5
    80002326:	f16a8a93          	addi	s5,s5,-234 # 80007238 <etext+0x238>
    printf("\n");
    8000232a:	00005a17          	auipc	s4,0x5
    8000232e:	d4ea0a13          	addi	s4,s4,-690 # 80007078 <etext+0x78>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002332:	00005b97          	auipc	s7,0x5
    80002336:	436b8b93          	addi	s7,s7,1078 # 80007768 <states.0>
    8000233a:	a831                	j	80002356 <procdump+0x7c>
    printf("%d\t%s\t%ld\t%s", p->pid, state, p->ctime, p->name);
    8000233c:	6b14                	ld	a3,16(a4)
    8000233e:	ed872583          	lw	a1,-296(a4)
    80002342:	8556                	mv	a0,s5
    80002344:	9b6fe0ef          	jal	800004fa <printf>
    printf("\n");
    80002348:	8552                	mv	a0,s4
    8000234a:	9b0fe0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    8000234e:	17048493          	addi	s1,s1,368
    80002352:	03248263          	beq	s1,s2,80002376 <procdump+0x9c>
    if(p->state == UNUSED)
    80002356:	8726                	mv	a4,s1
    80002358:	ec04a783          	lw	a5,-320(s1)
    8000235c:	dbed                	beqz	a5,8000234e <procdump+0x74>
      state = "???";
    8000235e:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002360:	fcfb6ee3          	bltu	s6,a5,8000233c <procdump+0x62>
    80002364:	02079693          	slli	a3,a5,0x20
    80002368:	01d6d793          	srli	a5,a3,0x1d
    8000236c:	97de                	add	a5,a5,s7
    8000236e:	6390                	ld	a2,0(a5)
    80002370:	f671                	bnez	a2,8000233c <procdump+0x62>
      state = "???";
    80002372:	864e                	mv	a2,s3
    80002374:	b7e1                	j	8000233c <procdump+0x62>
  }
}
    80002376:	60a6                	ld	ra,72(sp)
    80002378:	6406                	ld	s0,64(sp)
    8000237a:	74e2                	ld	s1,56(sp)
    8000237c:	7942                	ld	s2,48(sp)
    8000237e:	79a2                	ld	s3,40(sp)
    80002380:	7a02                	ld	s4,32(sp)
    80002382:	6ae2                	ld	s5,24(sp)
    80002384:	6b42                	ld	s6,16(sp)
    80002386:	6ba2                	ld	s7,8(sp)
    80002388:	6161                	addi	sp,sp,80
    8000238a:	8082                	ret

000000008000238c <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    8000238c:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002390:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    80002394:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    80002396:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    80002398:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    8000239c:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    800023a0:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    800023a4:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    800023a8:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800023ac:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    800023b0:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    800023b4:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    800023b8:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    800023bc:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800023c0:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800023c4:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    800023c8:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    800023ca:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    800023cc:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800023d0:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800023d4:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800023d8:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800023dc:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800023e0:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    800023e4:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800023e8:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    800023ec:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    800023f0:	0685bd83          	ld	s11,104(a1)
        
        ret
    800023f4:	8082                	ret

00000000800023f6 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800023f6:	1141                	addi	sp,sp,-16
    800023f8:	e406                	sd	ra,8(sp)
    800023fa:	e022                	sd	s0,0(sp)
    800023fc:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800023fe:	00005597          	auipc	a1,0x5
    80002402:	e7a58593          	addi	a1,a1,-390 # 80007278 <etext+0x278>
    80002406:	00016517          	auipc	a0,0x16
    8000240a:	f3250513          	addi	a0,a0,-206 # 80018338 <tickslock>
    8000240e:	f40fe0ef          	jal	80000b4e <initlock>
}
    80002412:	60a2                	ld	ra,8(sp)
    80002414:	6402                	ld	s0,0(sp)
    80002416:	0141                	addi	sp,sp,16
    80002418:	8082                	ret

000000008000241a <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    8000241a:	1141                	addi	sp,sp,-16
    8000241c:	e422                	sd	s0,8(sp)
    8000241e:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002420:	00003797          	auipc	a5,0x3
    80002424:	fa078793          	addi	a5,a5,-96 # 800053c0 <kernelvec>
    80002428:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    8000242c:	6422                	ld	s0,8(sp)
    8000242e:	0141                	addi	sp,sp,16
    80002430:	8082                	ret

0000000080002432 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80002432:	1141                	addi	sp,sp,-16
    80002434:	e406                	sd	ra,8(sp)
    80002436:	e022                	sd	s0,0(sp)
    80002438:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000243a:	c94ff0ef          	jal	800018ce <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000243e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80002442:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002444:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002448:	04000737          	lui	a4,0x4000
    8000244c:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    8000244e:	0732                	slli	a4,a4,0xc
    80002450:	00004797          	auipc	a5,0x4
    80002454:	bb078793          	addi	a5,a5,-1104 # 80006000 <_trampoline>
    80002458:	00004697          	auipc	a3,0x4
    8000245c:	ba868693          	addi	a3,a3,-1112 # 80006000 <_trampoline>
    80002460:	8f95                	sub	a5,a5,a3
    80002462:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002464:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002468:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    8000246a:	18002773          	csrr	a4,satp
    8000246e:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002470:	6d38                	ld	a4,88(a0)
    80002472:	613c                	ld	a5,64(a0)
    80002474:	6685                	lui	a3,0x1
    80002476:	97b6                	add	a5,a5,a3
    80002478:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    8000247a:	6d3c                	ld	a5,88(a0)
    8000247c:	00000717          	auipc	a4,0x0
    80002480:	0f870713          	addi	a4,a4,248 # 80002574 <usertrap>
    80002484:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    80002486:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    80002488:	8712                	mv	a4,tp
    8000248a:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000248c:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002490:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002494:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002498:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    8000249c:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    8000249e:	6f9c                	ld	a5,24(a5)
    800024a0:	14179073          	csrw	sepc,a5
}
    800024a4:	60a2                	ld	ra,8(sp)
    800024a6:	6402                	ld	s0,0(sp)
    800024a8:	0141                	addi	sp,sp,16
    800024aa:	8082                	ret

00000000800024ac <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800024ac:	1101                	addi	sp,sp,-32
    800024ae:	ec06                	sd	ra,24(sp)
    800024b0:	e822                	sd	s0,16(sp)
    800024b2:	1000                	addi	s0,sp,32
  if(cpuid() == 0){
    800024b4:	beeff0ef          	jal	800018a2 <cpuid>
    800024b8:	cd11                	beqz	a0,800024d4 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    800024ba:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800024be:	000f4737          	lui	a4,0xf4
    800024c2:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800024c6:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    800024c8:	14d79073          	csrw	stimecmp,a5
}
    800024cc:	60e2                	ld	ra,24(sp)
    800024ce:	6442                	ld	s0,16(sp)
    800024d0:	6105                	addi	sp,sp,32
    800024d2:	8082                	ret
    800024d4:	e426                	sd	s1,8(sp)
    acquire(&tickslock);
    800024d6:	00016497          	auipc	s1,0x16
    800024da:	e6248493          	addi	s1,s1,-414 # 80018338 <tickslock>
    800024de:	8526                	mv	a0,s1
    800024e0:	eeefe0ef          	jal	80000bce <acquire>
    ticks++;
    800024e4:	00008517          	auipc	a0,0x8
    800024e8:	d2450513          	addi	a0,a0,-732 # 8000a208 <ticks>
    800024ec:	411c                	lw	a5,0(a0)
    800024ee:	2785                	addiw	a5,a5,1
    800024f0:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    800024f2:	a45ff0ef          	jal	80001f36 <wakeup>
    release(&tickslock);
    800024f6:	8526                	mv	a0,s1
    800024f8:	f6efe0ef          	jal	80000c66 <release>
    800024fc:	64a2                	ld	s1,8(sp)
    800024fe:	bf75                	j	800024ba <clockintr+0xe>

0000000080002500 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80002500:	1101                	addi	sp,sp,-32
    80002502:	ec06                	sd	ra,24(sp)
    80002504:	e822                	sd	s0,16(sp)
    80002506:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002508:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    8000250c:	57fd                	li	a5,-1
    8000250e:	17fe                	slli	a5,a5,0x3f
    80002510:	07a5                	addi	a5,a5,9
    80002512:	00f70c63          	beq	a4,a5,8000252a <devintr+0x2a>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    80002516:	57fd                	li	a5,-1
    80002518:	17fe                	slli	a5,a5,0x3f
    8000251a:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    8000251c:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    8000251e:	04f70763          	beq	a4,a5,8000256c <devintr+0x6c>
  }
}
    80002522:	60e2                	ld	ra,24(sp)
    80002524:	6442                	ld	s0,16(sp)
    80002526:	6105                	addi	sp,sp,32
    80002528:	8082                	ret
    8000252a:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    8000252c:	741020ef          	jal	8000546c <plic_claim>
    80002530:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    80002532:	47a9                	li	a5,10
    80002534:	00f50963          	beq	a0,a5,80002546 <devintr+0x46>
    } else if(irq == VIRTIO0_IRQ){
    80002538:	4785                	li	a5,1
    8000253a:	00f50963          	beq	a0,a5,8000254c <devintr+0x4c>
    return 1;
    8000253e:	4505                	li	a0,1
    } else if(irq){
    80002540:	e889                	bnez	s1,80002552 <devintr+0x52>
    80002542:	64a2                	ld	s1,8(sp)
    80002544:	bff9                	j	80002522 <devintr+0x22>
      uartintr();
    80002546:	c6afe0ef          	jal	800009b0 <uartintr>
    if(irq)
    8000254a:	a819                	j	80002560 <devintr+0x60>
      virtio_disk_intr();
    8000254c:	3e6030ef          	jal	80005932 <virtio_disk_intr>
    if(irq)
    80002550:	a801                	j	80002560 <devintr+0x60>
      printf("unexpected interrupt irq=%d\n", irq);
    80002552:	85a6                	mv	a1,s1
    80002554:	00005517          	auipc	a0,0x5
    80002558:	d2c50513          	addi	a0,a0,-724 # 80007280 <etext+0x280>
    8000255c:	f9ffd0ef          	jal	800004fa <printf>
      plic_complete(irq);
    80002560:	8526                	mv	a0,s1
    80002562:	72b020ef          	jal	8000548c <plic_complete>
    return 1;
    80002566:	4505                	li	a0,1
    80002568:	64a2                	ld	s1,8(sp)
    8000256a:	bf65                	j	80002522 <devintr+0x22>
    clockintr();
    8000256c:	f41ff0ef          	jal	800024ac <clockintr>
    return 2;
    80002570:	4509                	li	a0,2
    80002572:	bf45                	j	80002522 <devintr+0x22>

0000000080002574 <usertrap>:
{
    80002574:	1101                	addi	sp,sp,-32
    80002576:	ec06                	sd	ra,24(sp)
    80002578:	e822                	sd	s0,16(sp)
    8000257a:	e426                	sd	s1,8(sp)
    8000257c:	e04a                	sd	s2,0(sp)
    8000257e:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002580:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    80002584:	1007f793          	andi	a5,a5,256
    80002588:	eba5                	bnez	a5,800025f8 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000258a:	00003797          	auipc	a5,0x3
    8000258e:	e3678793          	addi	a5,a5,-458 # 800053c0 <kernelvec>
    80002592:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002596:	b38ff0ef          	jal	800018ce <myproc>
    8000259a:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    8000259c:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000259e:	14102773          	csrr	a4,sepc
    800025a2:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    800025a4:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    800025a8:	47a1                	li	a5,8
    800025aa:	04f70d63          	beq	a4,a5,80002604 <usertrap+0x90>
  } else if((which_dev = devintr()) != 0){
    800025ae:	f53ff0ef          	jal	80002500 <devintr>
    800025b2:	892a                	mv	s2,a0
    800025b4:	e945                	bnez	a0,80002664 <usertrap+0xf0>
    800025b6:	14202773          	csrr	a4,scause
  } else if((r_scause() == 15 || r_scause() == 13) &&
    800025ba:	47bd                	li	a5,15
    800025bc:	08f70863          	beq	a4,a5,8000264c <usertrap+0xd8>
    800025c0:	14202773          	csrr	a4,scause
    800025c4:	47b5                	li	a5,13
    800025c6:	08f70363          	beq	a4,a5,8000264c <usertrap+0xd8>
    800025ca:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    800025ce:	5890                	lw	a2,48(s1)
    800025d0:	00005517          	auipc	a0,0x5
    800025d4:	cf050513          	addi	a0,a0,-784 # 800072c0 <etext+0x2c0>
    800025d8:	f23fd0ef          	jal	800004fa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800025dc:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    800025e0:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    800025e4:	00005517          	auipc	a0,0x5
    800025e8:	d0c50513          	addi	a0,a0,-756 # 800072f0 <etext+0x2f0>
    800025ec:	f0ffd0ef          	jal	800004fa <printf>
    setkilled(p);
    800025f0:	8526                	mv	a0,s1
    800025f2:	b0dff0ef          	jal	800020fe <setkilled>
    800025f6:	a035                	j	80002622 <usertrap+0xae>
    panic("usertrap: not from user mode");
    800025f8:	00005517          	auipc	a0,0x5
    800025fc:	ca850513          	addi	a0,a0,-856 # 800072a0 <etext+0x2a0>
    80002600:	9e0fe0ef          	jal	800007e0 <panic>
    if(killed(p))
    80002604:	b1fff0ef          	jal	80002122 <killed>
    80002608:	ed15                	bnez	a0,80002644 <usertrap+0xd0>
    p->trapframe->epc += 4;
    8000260a:	6cb8                	ld	a4,88(s1)
    8000260c:	6f1c                	ld	a5,24(a4)
    8000260e:	0791                	addi	a5,a5,4
    80002610:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002612:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002616:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000261a:	10079073          	csrw	sstatus,a5
    syscall();
    8000261e:	246000ef          	jal	80002864 <syscall>
  if(killed(p))
    80002622:	8526                	mv	a0,s1
    80002624:	affff0ef          	jal	80002122 <killed>
    80002628:	e139                	bnez	a0,8000266e <usertrap+0xfa>
  prepare_return();
    8000262a:	e09ff0ef          	jal	80002432 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    8000262e:	68a8                	ld	a0,80(s1)
    80002630:	8131                	srli	a0,a0,0xc
    80002632:	57fd                	li	a5,-1
    80002634:	17fe                	slli	a5,a5,0x3f
    80002636:	8d5d                	or	a0,a0,a5
}
    80002638:	60e2                	ld	ra,24(sp)
    8000263a:	6442                	ld	s0,16(sp)
    8000263c:	64a2                	ld	s1,8(sp)
    8000263e:	6902                	ld	s2,0(sp)
    80002640:	6105                	addi	sp,sp,32
    80002642:	8082                	ret
      kexit(-1);
    80002644:	557d                	li	a0,-1
    80002646:	9b1ff0ef          	jal	80001ff6 <kexit>
    8000264a:	b7c1                	j	8000260a <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r" (x) );
    8000264c:	143025f3          	csrr	a1,stval
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002650:	14202673          	csrr	a2,scause
            vmfault(p->pagetable, r_stval(), (r_scause() == 13)? 1 : 0) != 0) {
    80002654:	164d                	addi	a2,a2,-13 # ff3 <_entry-0x7ffff00d>
    80002656:	00163613          	seqz	a2,a2
    8000265a:	68a8                	ld	a0,80(s1)
    8000265c:	f05fe0ef          	jal	80001560 <vmfault>
  } else if((r_scause() == 15 || r_scause() == 13) &&
    80002660:	f169                	bnez	a0,80002622 <usertrap+0xae>
    80002662:	b7a5                	j	800025ca <usertrap+0x56>
  if(killed(p))
    80002664:	8526                	mv	a0,s1
    80002666:	abdff0ef          	jal	80002122 <killed>
    8000266a:	c511                	beqz	a0,80002676 <usertrap+0x102>
    8000266c:	a011                	j	80002670 <usertrap+0xfc>
    8000266e:	4901                	li	s2,0
    kexit(-1);
    80002670:	557d                	li	a0,-1
    80002672:	985ff0ef          	jal	80001ff6 <kexit>
  if(which_dev == 2)
    80002676:	4789                	li	a5,2
    80002678:	faf919e3          	bne	s2,a5,8000262a <usertrap+0xb6>
    yield();
    8000267c:	843ff0ef          	jal	80001ebe <yield>
    80002680:	b76d                	j	8000262a <usertrap+0xb6>

0000000080002682 <kerneltrap>:
{
    80002682:	7179                	addi	sp,sp,-48
    80002684:	f406                	sd	ra,40(sp)
    80002686:	f022                	sd	s0,32(sp)
    80002688:	ec26                	sd	s1,24(sp)
    8000268a:	e84a                	sd	s2,16(sp)
    8000268c:	e44e                	sd	s3,8(sp)
    8000268e:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002690:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002694:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002698:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    8000269c:	1004f793          	andi	a5,s1,256
    800026a0:	c795                	beqz	a5,800026cc <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800026a2:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800026a6:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    800026a8:	eb85                	bnez	a5,800026d8 <kerneltrap+0x56>
  if((which_dev = devintr()) == 0){
    800026aa:	e57ff0ef          	jal	80002500 <devintr>
    800026ae:	c91d                	beqz	a0,800026e4 <kerneltrap+0x62>
  if(which_dev == 2 && myproc() != 0)
    800026b0:	4789                	li	a5,2
    800026b2:	04f50a63          	beq	a0,a5,80002706 <kerneltrap+0x84>
  asm volatile("csrw sepc, %0" : : "r" (x));
    800026b6:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800026ba:	10049073          	csrw	sstatus,s1
}
    800026be:	70a2                	ld	ra,40(sp)
    800026c0:	7402                	ld	s0,32(sp)
    800026c2:	64e2                	ld	s1,24(sp)
    800026c4:	6942                	ld	s2,16(sp)
    800026c6:	69a2                	ld	s3,8(sp)
    800026c8:	6145                	addi	sp,sp,48
    800026ca:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800026cc:	00005517          	auipc	a0,0x5
    800026d0:	c4c50513          	addi	a0,a0,-948 # 80007318 <etext+0x318>
    800026d4:	90cfe0ef          	jal	800007e0 <panic>
    panic("kerneltrap: interrupts enabled");
    800026d8:	00005517          	auipc	a0,0x5
    800026dc:	c6850513          	addi	a0,a0,-920 # 80007340 <etext+0x340>
    800026e0:	900fe0ef          	jal	800007e0 <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800026e4:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    800026e8:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    800026ec:	85ce                	mv	a1,s3
    800026ee:	00005517          	auipc	a0,0x5
    800026f2:	c7250513          	addi	a0,a0,-910 # 80007360 <etext+0x360>
    800026f6:	e05fd0ef          	jal	800004fa <printf>
    panic("kerneltrap");
    800026fa:	00005517          	auipc	a0,0x5
    800026fe:	c8e50513          	addi	a0,a0,-882 # 80007388 <etext+0x388>
    80002702:	8defe0ef          	jal	800007e0 <panic>
  if(which_dev == 2 && myproc() != 0)
    80002706:	9c8ff0ef          	jal	800018ce <myproc>
    8000270a:	d555                	beqz	a0,800026b6 <kerneltrap+0x34>
    yield();
    8000270c:	fb2ff0ef          	jal	80001ebe <yield>
    80002710:	b75d                	j	800026b6 <kerneltrap+0x34>

0000000080002712 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002712:	1101                	addi	sp,sp,-32
    80002714:	ec06                	sd	ra,24(sp)
    80002716:	e822                	sd	s0,16(sp)
    80002718:	e426                	sd	s1,8(sp)
    8000271a:	1000                	addi	s0,sp,32
    8000271c:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    8000271e:	9b0ff0ef          	jal	800018ce <myproc>
  switch (n) {
    80002722:	4795                	li	a5,5
    80002724:	0497e163          	bltu	a5,s1,80002766 <argraw+0x54>
    80002728:	048a                	slli	s1,s1,0x2
    8000272a:	00005717          	auipc	a4,0x5
    8000272e:	06e70713          	addi	a4,a4,110 # 80007798 <states.0+0x30>
    80002732:	94ba                	add	s1,s1,a4
    80002734:	409c                	lw	a5,0(s1)
    80002736:	97ba                	add	a5,a5,a4
    80002738:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    8000273a:	6d3c                	ld	a5,88(a0)
    8000273c:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    8000273e:	60e2                	ld	ra,24(sp)
    80002740:	6442                	ld	s0,16(sp)
    80002742:	64a2                	ld	s1,8(sp)
    80002744:	6105                	addi	sp,sp,32
    80002746:	8082                	ret
    return p->trapframe->a1;
    80002748:	6d3c                	ld	a5,88(a0)
    8000274a:	7fa8                	ld	a0,120(a5)
    8000274c:	bfcd                	j	8000273e <argraw+0x2c>
    return p->trapframe->a2;
    8000274e:	6d3c                	ld	a5,88(a0)
    80002750:	63c8                	ld	a0,128(a5)
    80002752:	b7f5                	j	8000273e <argraw+0x2c>
    return p->trapframe->a3;
    80002754:	6d3c                	ld	a5,88(a0)
    80002756:	67c8                	ld	a0,136(a5)
    80002758:	b7dd                	j	8000273e <argraw+0x2c>
    return p->trapframe->a4;
    8000275a:	6d3c                	ld	a5,88(a0)
    8000275c:	6bc8                	ld	a0,144(a5)
    8000275e:	b7c5                	j	8000273e <argraw+0x2c>
    return p->trapframe->a5;
    80002760:	6d3c                	ld	a5,88(a0)
    80002762:	6fc8                	ld	a0,152(a5)
    80002764:	bfe9                	j	8000273e <argraw+0x2c>
  panic("argraw");
    80002766:	00005517          	auipc	a0,0x5
    8000276a:	c3250513          	addi	a0,a0,-974 # 80007398 <etext+0x398>
    8000276e:	872fe0ef          	jal	800007e0 <panic>

0000000080002772 <fetchaddr>:
{
    80002772:	1101                	addi	sp,sp,-32
    80002774:	ec06                	sd	ra,24(sp)
    80002776:	e822                	sd	s0,16(sp)
    80002778:	e426                	sd	s1,8(sp)
    8000277a:	e04a                	sd	s2,0(sp)
    8000277c:	1000                	addi	s0,sp,32
    8000277e:	84aa                	mv	s1,a0
    80002780:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002782:	94cff0ef          	jal	800018ce <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002786:	653c                	ld	a5,72(a0)
    80002788:	02f4f663          	bgeu	s1,a5,800027b4 <fetchaddr+0x42>
    8000278c:	00848713          	addi	a4,s1,8
    80002790:	02e7e463          	bltu	a5,a4,800027b8 <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002794:	46a1                	li	a3,8
    80002796:	8626                	mv	a2,s1
    80002798:	85ca                	mv	a1,s2
    8000279a:	6928                	ld	a0,80(a0)
    8000279c:	f2bfe0ef          	jal	800016c6 <copyin>
    800027a0:	00a03533          	snez	a0,a0
    800027a4:	40a00533          	neg	a0,a0
}
    800027a8:	60e2                	ld	ra,24(sp)
    800027aa:	6442                	ld	s0,16(sp)
    800027ac:	64a2                	ld	s1,8(sp)
    800027ae:	6902                	ld	s2,0(sp)
    800027b0:	6105                	addi	sp,sp,32
    800027b2:	8082                	ret
    return -1;
    800027b4:	557d                	li	a0,-1
    800027b6:	bfcd                	j	800027a8 <fetchaddr+0x36>
    800027b8:	557d                	li	a0,-1
    800027ba:	b7fd                	j	800027a8 <fetchaddr+0x36>

00000000800027bc <fetchstr>:
{
    800027bc:	7179                	addi	sp,sp,-48
    800027be:	f406                	sd	ra,40(sp)
    800027c0:	f022                	sd	s0,32(sp)
    800027c2:	ec26                	sd	s1,24(sp)
    800027c4:	e84a                	sd	s2,16(sp)
    800027c6:	e44e                	sd	s3,8(sp)
    800027c8:	1800                	addi	s0,sp,48
    800027ca:	892a                	mv	s2,a0
    800027cc:	84ae                	mv	s1,a1
    800027ce:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    800027d0:	8feff0ef          	jal	800018ce <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    800027d4:	86ce                	mv	a3,s3
    800027d6:	864a                	mv	a2,s2
    800027d8:	85a6                	mv	a1,s1
    800027da:	6928                	ld	a0,80(a0)
    800027dc:	cadfe0ef          	jal	80001488 <copyinstr>
    800027e0:	00054c63          	bltz	a0,800027f8 <fetchstr+0x3c>
  return strlen(buf);
    800027e4:	8526                	mv	a0,s1
    800027e6:	e2cfe0ef          	jal	80000e12 <strlen>
}
    800027ea:	70a2                	ld	ra,40(sp)
    800027ec:	7402                	ld	s0,32(sp)
    800027ee:	64e2                	ld	s1,24(sp)
    800027f0:	6942                	ld	s2,16(sp)
    800027f2:	69a2                	ld	s3,8(sp)
    800027f4:	6145                	addi	sp,sp,48
    800027f6:	8082                	ret
    return -1;
    800027f8:	557d                	li	a0,-1
    800027fa:	bfc5                	j	800027ea <fetchstr+0x2e>

00000000800027fc <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    800027fc:	1101                	addi	sp,sp,-32
    800027fe:	ec06                	sd	ra,24(sp)
    80002800:	e822                	sd	s0,16(sp)
    80002802:	e426                	sd	s1,8(sp)
    80002804:	1000                	addi	s0,sp,32
    80002806:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002808:	f0bff0ef          	jal	80002712 <argraw>
    8000280c:	c088                	sw	a0,0(s1)
}
    8000280e:	60e2                	ld	ra,24(sp)
    80002810:	6442                	ld	s0,16(sp)
    80002812:	64a2                	ld	s1,8(sp)
    80002814:	6105                	addi	sp,sp,32
    80002816:	8082                	ret

0000000080002818 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002818:	1101                	addi	sp,sp,-32
    8000281a:	ec06                	sd	ra,24(sp)
    8000281c:	e822                	sd	s0,16(sp)
    8000281e:	e426                	sd	s1,8(sp)
    80002820:	1000                	addi	s0,sp,32
    80002822:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002824:	eefff0ef          	jal	80002712 <argraw>
    80002828:	e088                	sd	a0,0(s1)
}
    8000282a:	60e2                	ld	ra,24(sp)
    8000282c:	6442                	ld	s0,16(sp)
    8000282e:	64a2                	ld	s1,8(sp)
    80002830:	6105                	addi	sp,sp,32
    80002832:	8082                	ret

0000000080002834 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002834:	7179                	addi	sp,sp,-48
    80002836:	f406                	sd	ra,40(sp)
    80002838:	f022                	sd	s0,32(sp)
    8000283a:	ec26                	sd	s1,24(sp)
    8000283c:	e84a                	sd	s2,16(sp)
    8000283e:	1800                	addi	s0,sp,48
    80002840:	84ae                	mv	s1,a1
    80002842:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    80002844:	fd840593          	addi	a1,s0,-40
    80002848:	fd1ff0ef          	jal	80002818 <argaddr>
  return fetchstr(addr, buf, max);
    8000284c:	864a                	mv	a2,s2
    8000284e:	85a6                	mv	a1,s1
    80002850:	fd843503          	ld	a0,-40(s0)
    80002854:	f69ff0ef          	jal	800027bc <fetchstr>
}
    80002858:	70a2                	ld	ra,40(sp)
    8000285a:	7402                	ld	s0,32(sp)
    8000285c:	64e2                	ld	s1,24(sp)
    8000285e:	6942                	ld	s2,16(sp)
    80002860:	6145                	addi	sp,sp,48
    80002862:	8082                	ret

0000000080002864 <syscall>:
[SYS_getreadcount] sys_getreadcount,
};

void
syscall(void)
{
    80002864:	1101                	addi	sp,sp,-32
    80002866:	ec06                	sd	ra,24(sp)
    80002868:	e822                	sd	s0,16(sp)
    8000286a:	e426                	sd	s1,8(sp)
    8000286c:	e04a                	sd	s2,0(sp)
    8000286e:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002870:	85eff0ef          	jal	800018ce <myproc>
    80002874:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002876:	05853903          	ld	s2,88(a0)
    8000287a:	0a893783          	ld	a5,168(s2)
    8000287e:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002882:	37fd                	addiw	a5,a5,-1
    80002884:	4755                	li	a4,21
    80002886:	00f76f63          	bltu	a4,a5,800028a4 <syscall+0x40>
    8000288a:	00369713          	slli	a4,a3,0x3
    8000288e:	00005797          	auipc	a5,0x5
    80002892:	f2278793          	addi	a5,a5,-222 # 800077b0 <syscalls>
    80002896:	97ba                	add	a5,a5,a4
    80002898:	639c                	ld	a5,0(a5)
    8000289a:	c789                	beqz	a5,800028a4 <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    8000289c:	9782                	jalr	a5
    8000289e:	06a93823          	sd	a0,112(s2)
    800028a2:	a829                	j	800028bc <syscall+0x58>
  } else {
    printf("%d %s: unknown sys call %d\n",
    800028a4:	15848613          	addi	a2,s1,344
    800028a8:	588c                	lw	a1,48(s1)
    800028aa:	00005517          	auipc	a0,0x5
    800028ae:	af650513          	addi	a0,a0,-1290 # 800073a0 <etext+0x3a0>
    800028b2:	c49fd0ef          	jal	800004fa <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    800028b6:	6cbc                	ld	a5,88(s1)
    800028b8:	577d                	li	a4,-1
    800028ba:	fbb8                	sd	a4,112(a5)
  }
}
    800028bc:	60e2                	ld	ra,24(sp)
    800028be:	6442                	ld	s0,16(sp)
    800028c0:	64a2                	ld	s1,8(sp)
    800028c2:	6902                	ld	s2,0(sp)
    800028c4:	6105                	addi	sp,sp,32
    800028c6:	8082                	ret

00000000800028c8 <sys_exit>:
  uint64 count;
} readcount;

uint64
sys_exit(void)
{
    800028c8:	1101                	addi	sp,sp,-32
    800028ca:	ec06                	sd	ra,24(sp)
    800028cc:	e822                	sd	s0,16(sp)
    800028ce:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    800028d0:	fec40593          	addi	a1,s0,-20
    800028d4:	4501                	li	a0,0
    800028d6:	f27ff0ef          	jal	800027fc <argint>
  kexit(n);
    800028da:	fec42503          	lw	a0,-20(s0)
    800028de:	f18ff0ef          	jal	80001ff6 <kexit>
  return 0;  // not reached
}
    800028e2:	4501                	li	a0,0
    800028e4:	60e2                	ld	ra,24(sp)
    800028e6:	6442                	ld	s0,16(sp)
    800028e8:	6105                	addi	sp,sp,32
    800028ea:	8082                	ret

00000000800028ec <sys_getpid>:

uint64
sys_getpid(void)
{
    800028ec:	1141                	addi	sp,sp,-16
    800028ee:	e406                	sd	ra,8(sp)
    800028f0:	e022                	sd	s0,0(sp)
    800028f2:	0800                	addi	s0,sp,16
  return myproc()->pid;
    800028f4:	fdbfe0ef          	jal	800018ce <myproc>
}
    800028f8:	5908                	lw	a0,48(a0)
    800028fa:	60a2                	ld	ra,8(sp)
    800028fc:	6402                	ld	s0,0(sp)
    800028fe:	0141                	addi	sp,sp,16
    80002900:	8082                	ret

0000000080002902 <sys_fork>:

uint64
sys_fork(void)
{
    80002902:	1141                	addi	sp,sp,-16
    80002904:	e406                	sd	ra,8(sp)
    80002906:	e022                	sd	s0,0(sp)
    80002908:	0800                	addi	s0,sp,16
  return kfork();
    8000290a:	b3aff0ef          	jal	80001c44 <kfork>
}
    8000290e:	60a2                	ld	ra,8(sp)
    80002910:	6402                	ld	s0,0(sp)
    80002912:	0141                	addi	sp,sp,16
    80002914:	8082                	ret

0000000080002916 <sys_wait>:

uint64
sys_wait(void)
{
    80002916:	1101                	addi	sp,sp,-32
    80002918:	ec06                	sd	ra,24(sp)
    8000291a:	e822                	sd	s0,16(sp)
    8000291c:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    8000291e:	fe840593          	addi	a1,s0,-24
    80002922:	4501                	li	a0,0
    80002924:	ef5ff0ef          	jal	80002818 <argaddr>
  return kwait(p);
    80002928:	fe843503          	ld	a0,-24(s0)
    8000292c:	821ff0ef          	jal	8000214c <kwait>
}
    80002930:	60e2                	ld	ra,24(sp)
    80002932:	6442                	ld	s0,16(sp)
    80002934:	6105                	addi	sp,sp,32
    80002936:	8082                	ret

0000000080002938 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002938:	7179                	addi	sp,sp,-48
    8000293a:	f406                	sd	ra,40(sp)
    8000293c:	f022                	sd	s0,32(sp)
    8000293e:	ec26                	sd	s1,24(sp)
    80002940:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002942:	fd840593          	addi	a1,s0,-40
    80002946:	4501                	li	a0,0
    80002948:	eb5ff0ef          	jal	800027fc <argint>
  argint(1, &t);
    8000294c:	fdc40593          	addi	a1,s0,-36
    80002950:	4505                	li	a0,1
    80002952:	eabff0ef          	jal	800027fc <argint>
  addr = myproc()->sz;
    80002956:	f79fe0ef          	jal	800018ce <myproc>
    8000295a:	6524                	ld	s1,72(a0)

  if(t == SBRK_EAGER || n < 0) {
    8000295c:	fdc42703          	lw	a4,-36(s0)
    80002960:	4785                	li	a5,1
    80002962:	02f70163          	beq	a4,a5,80002984 <sys_sbrk+0x4c>
    80002966:	fd842783          	lw	a5,-40(s0)
    8000296a:	0007cd63          	bltz	a5,80002984 <sys_sbrk+0x4c>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
    8000296e:	97a6                	add	a5,a5,s1
    80002970:	0297e863          	bltu	a5,s1,800029a0 <sys_sbrk+0x68>
      return -1;
    myproc()->sz += n;
    80002974:	f5bfe0ef          	jal	800018ce <myproc>
    80002978:	fd842703          	lw	a4,-40(s0)
    8000297c:	653c                	ld	a5,72(a0)
    8000297e:	97ba                	add	a5,a5,a4
    80002980:	e53c                	sd	a5,72(a0)
    80002982:	a039                	j	80002990 <sys_sbrk+0x58>
    if(growproc(n) < 0) {
    80002984:	fd842503          	lw	a0,-40(s0)
    80002988:	a6cff0ef          	jal	80001bf4 <growproc>
    8000298c:	00054863          	bltz	a0,8000299c <sys_sbrk+0x64>
  }
  return addr;
}
    80002990:	8526                	mv	a0,s1
    80002992:	70a2                	ld	ra,40(sp)
    80002994:	7402                	ld	s0,32(sp)
    80002996:	64e2                	ld	s1,24(sp)
    80002998:	6145                	addi	sp,sp,48
    8000299a:	8082                	ret
      return -1;
    8000299c:	54fd                	li	s1,-1
    8000299e:	bfcd                	j	80002990 <sys_sbrk+0x58>
      return -1;
    800029a0:	54fd                	li	s1,-1
    800029a2:	b7fd                	j	80002990 <sys_sbrk+0x58>

00000000800029a4 <sys_pause>:

uint64
sys_pause(void)
{
    800029a4:	7139                	addi	sp,sp,-64
    800029a6:	fc06                	sd	ra,56(sp)
    800029a8:	f822                	sd	s0,48(sp)
    800029aa:	f04a                	sd	s2,32(sp)
    800029ac:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    800029ae:	fcc40593          	addi	a1,s0,-52
    800029b2:	4501                	li	a0,0
    800029b4:	e49ff0ef          	jal	800027fc <argint>
  if(n < 0)
    800029b8:	fcc42783          	lw	a5,-52(s0)
    800029bc:	0607c763          	bltz	a5,80002a2a <sys_pause+0x86>
    n = 0;
  acquire(&tickslock);
    800029c0:	00016517          	auipc	a0,0x16
    800029c4:	97850513          	addi	a0,a0,-1672 # 80018338 <tickslock>
    800029c8:	a06fe0ef          	jal	80000bce <acquire>
  ticks0 = ticks;
    800029cc:	00008917          	auipc	s2,0x8
    800029d0:	83c92903          	lw	s2,-1988(s2) # 8000a208 <ticks>
  while(ticks - ticks0 < n){
    800029d4:	fcc42783          	lw	a5,-52(s0)
    800029d8:	cf8d                	beqz	a5,80002a12 <sys_pause+0x6e>
    800029da:	f426                	sd	s1,40(sp)
    800029dc:	ec4e                	sd	s3,24(sp)
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    800029de:	00016997          	auipc	s3,0x16
    800029e2:	95a98993          	addi	s3,s3,-1702 # 80018338 <tickslock>
    800029e6:	00008497          	auipc	s1,0x8
    800029ea:	82248493          	addi	s1,s1,-2014 # 8000a208 <ticks>
    if(killed(myproc())){
    800029ee:	ee1fe0ef          	jal	800018ce <myproc>
    800029f2:	f30ff0ef          	jal	80002122 <killed>
    800029f6:	ed0d                	bnez	a0,80002a30 <sys_pause+0x8c>
    sleep(&ticks, &tickslock);
    800029f8:	85ce                	mv	a1,s3
    800029fa:	8526                	mv	a0,s1
    800029fc:	ceeff0ef          	jal	80001eea <sleep>
  while(ticks - ticks0 < n){
    80002a00:	409c                	lw	a5,0(s1)
    80002a02:	412787bb          	subw	a5,a5,s2
    80002a06:	fcc42703          	lw	a4,-52(s0)
    80002a0a:	fee7e2e3          	bltu	a5,a4,800029ee <sys_pause+0x4a>
    80002a0e:	74a2                	ld	s1,40(sp)
    80002a10:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002a12:	00016517          	auipc	a0,0x16
    80002a16:	92650513          	addi	a0,a0,-1754 # 80018338 <tickslock>
    80002a1a:	a4cfe0ef          	jal	80000c66 <release>
  return 0;
    80002a1e:	4501                	li	a0,0
}
    80002a20:	70e2                	ld	ra,56(sp)
    80002a22:	7442                	ld	s0,48(sp)
    80002a24:	7902                	ld	s2,32(sp)
    80002a26:	6121                	addi	sp,sp,64
    80002a28:	8082                	ret
    n = 0;
    80002a2a:	fc042623          	sw	zero,-52(s0)
    80002a2e:	bf49                	j	800029c0 <sys_pause+0x1c>
      release(&tickslock);
    80002a30:	00016517          	auipc	a0,0x16
    80002a34:	90850513          	addi	a0,a0,-1784 # 80018338 <tickslock>
    80002a38:	a2efe0ef          	jal	80000c66 <release>
      return -1;
    80002a3c:	557d                	li	a0,-1
    80002a3e:	74a2                	ld	s1,40(sp)
    80002a40:	69e2                	ld	s3,24(sp)
    80002a42:	bff9                	j	80002a20 <sys_pause+0x7c>

0000000080002a44 <sys_kill>:

uint64
sys_kill(void)
{
    80002a44:	1101                	addi	sp,sp,-32
    80002a46:	ec06                	sd	ra,24(sp)
    80002a48:	e822                	sd	s0,16(sp)
    80002a4a:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002a4c:	fec40593          	addi	a1,s0,-20
    80002a50:	4501                	li	a0,0
    80002a52:	dabff0ef          	jal	800027fc <argint>
  return kkill(pid);
    80002a56:	fec42503          	lw	a0,-20(s0)
    80002a5a:	e3eff0ef          	jal	80002098 <kkill>
}
    80002a5e:	60e2                	ld	ra,24(sp)
    80002a60:	6442                	ld	s0,16(sp)
    80002a62:	6105                	addi	sp,sp,32
    80002a64:	8082                	ret

0000000080002a66 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002a66:	1101                	addi	sp,sp,-32
    80002a68:	ec06                	sd	ra,24(sp)
    80002a6a:	e822                	sd	s0,16(sp)
    80002a6c:	e426                	sd	s1,8(sp)
    80002a6e:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002a70:	00016517          	auipc	a0,0x16
    80002a74:	8c850513          	addi	a0,a0,-1848 # 80018338 <tickslock>
    80002a78:	956fe0ef          	jal	80000bce <acquire>
  xticks = ticks;
    80002a7c:	00007497          	auipc	s1,0x7
    80002a80:	78c4a483          	lw	s1,1932(s1) # 8000a208 <ticks>
  release(&tickslock);
    80002a84:	00016517          	auipc	a0,0x16
    80002a88:	8b450513          	addi	a0,a0,-1868 # 80018338 <tickslock>
    80002a8c:	9dafe0ef          	jal	80000c66 <release>
  return xticks;
}
    80002a90:	02049513          	slli	a0,s1,0x20
    80002a94:	9101                	srli	a0,a0,0x20
    80002a96:	60e2                	ld	ra,24(sp)
    80002a98:	6442                	ld	s0,16(sp)
    80002a9a:	64a2                	ld	s1,8(sp)
    80002a9c:	6105                	addi	sp,sp,32
    80002a9e:	8082                	ret

0000000080002aa0 <sys_getreadcount>:

uint64
sys_getreadcount(void)
{
    80002aa0:	1101                	addi	sp,sp,-32
    80002aa2:	ec06                	sd	ra,24(sp)
    80002aa4:	e822                	sd	s0,16(sp)
    80002aa6:	e426                	sd	s1,8(sp)
    80002aa8:	1000                	addi	s0,sp,32
  uint64 count;

  acquire(&readcount.lock);
    80002aaa:	00020517          	auipc	a0,0x20
    80002aae:	ad650513          	addi	a0,a0,-1322 # 80022580 <readcount>
    80002ab2:	91cfe0ef          	jal	80000bce <acquire>
  count = readcount.count;
    80002ab6:	00020517          	auipc	a0,0x20
    80002aba:	aca50513          	addi	a0,a0,-1334 # 80022580 <readcount>
    80002abe:	6d04                	ld	s1,24(a0)
  release(&readcount.lock);
    80002ac0:	9a6fe0ef          	jal	80000c66 <release>
  return count;
}
    80002ac4:	8526                	mv	a0,s1
    80002ac6:	60e2                	ld	ra,24(sp)
    80002ac8:	6442                	ld	s0,16(sp)
    80002aca:	64a2                	ld	s1,8(sp)
    80002acc:	6105                	addi	sp,sp,32
    80002ace:	8082                	ret

0000000080002ad0 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002ad0:	7179                	addi	sp,sp,-48
    80002ad2:	f406                	sd	ra,40(sp)
    80002ad4:	f022                	sd	s0,32(sp)
    80002ad6:	ec26                	sd	s1,24(sp)
    80002ad8:	e84a                	sd	s2,16(sp)
    80002ada:	e44e                	sd	s3,8(sp)
    80002adc:	e052                	sd	s4,0(sp)
    80002ade:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002ae0:	00005597          	auipc	a1,0x5
    80002ae4:	8e058593          	addi	a1,a1,-1824 # 800073c0 <etext+0x3c0>
    80002ae8:	00016517          	auipc	a0,0x16
    80002aec:	86850513          	addi	a0,a0,-1944 # 80018350 <bcache>
    80002af0:	85efe0ef          	jal	80000b4e <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002af4:	0001e797          	auipc	a5,0x1e
    80002af8:	85c78793          	addi	a5,a5,-1956 # 80020350 <bcache+0x8000>
    80002afc:	0001e717          	auipc	a4,0x1e
    80002b00:	abc70713          	addi	a4,a4,-1348 # 800205b8 <bcache+0x8268>
    80002b04:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002b08:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002b0c:	00016497          	auipc	s1,0x16
    80002b10:	85c48493          	addi	s1,s1,-1956 # 80018368 <bcache+0x18>
    b->next = bcache.head.next;
    80002b14:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002b16:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002b18:	00005a17          	auipc	s4,0x5
    80002b1c:	8b0a0a13          	addi	s4,s4,-1872 # 800073c8 <etext+0x3c8>
    b->next = bcache.head.next;
    80002b20:	2b893783          	ld	a5,696(s2)
    80002b24:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002b26:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002b2a:	85d2                	mv	a1,s4
    80002b2c:	01048513          	addi	a0,s1,16
    80002b30:	322010ef          	jal	80003e52 <initsleeplock>
    bcache.head.next->prev = b;
    80002b34:	2b893783          	ld	a5,696(s2)
    80002b38:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002b3a:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002b3e:	45848493          	addi	s1,s1,1112
    80002b42:	fd349fe3          	bne	s1,s3,80002b20 <binit+0x50>
  }
}
    80002b46:	70a2                	ld	ra,40(sp)
    80002b48:	7402                	ld	s0,32(sp)
    80002b4a:	64e2                	ld	s1,24(sp)
    80002b4c:	6942                	ld	s2,16(sp)
    80002b4e:	69a2                	ld	s3,8(sp)
    80002b50:	6a02                	ld	s4,0(sp)
    80002b52:	6145                	addi	sp,sp,48
    80002b54:	8082                	ret

0000000080002b56 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002b56:	7179                	addi	sp,sp,-48
    80002b58:	f406                	sd	ra,40(sp)
    80002b5a:	f022                	sd	s0,32(sp)
    80002b5c:	ec26                	sd	s1,24(sp)
    80002b5e:	e84a                	sd	s2,16(sp)
    80002b60:	e44e                	sd	s3,8(sp)
    80002b62:	1800                	addi	s0,sp,48
    80002b64:	892a                	mv	s2,a0
    80002b66:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002b68:	00015517          	auipc	a0,0x15
    80002b6c:	7e850513          	addi	a0,a0,2024 # 80018350 <bcache>
    80002b70:	85efe0ef          	jal	80000bce <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002b74:	0001e497          	auipc	s1,0x1e
    80002b78:	a944b483          	ld	s1,-1388(s1) # 80020608 <bcache+0x82b8>
    80002b7c:	0001e797          	auipc	a5,0x1e
    80002b80:	a3c78793          	addi	a5,a5,-1476 # 800205b8 <bcache+0x8268>
    80002b84:	02f48b63          	beq	s1,a5,80002bba <bread+0x64>
    80002b88:	873e                	mv	a4,a5
    80002b8a:	a021                	j	80002b92 <bread+0x3c>
    80002b8c:	68a4                	ld	s1,80(s1)
    80002b8e:	02e48663          	beq	s1,a4,80002bba <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80002b92:	449c                	lw	a5,8(s1)
    80002b94:	ff279ce3          	bne	a5,s2,80002b8c <bread+0x36>
    80002b98:	44dc                	lw	a5,12(s1)
    80002b9a:	ff3799e3          	bne	a5,s3,80002b8c <bread+0x36>
      b->refcnt++;
    80002b9e:	40bc                	lw	a5,64(s1)
    80002ba0:	2785                	addiw	a5,a5,1
    80002ba2:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002ba4:	00015517          	auipc	a0,0x15
    80002ba8:	7ac50513          	addi	a0,a0,1964 # 80018350 <bcache>
    80002bac:	8bafe0ef          	jal	80000c66 <release>
      acquiresleep(&b->lock);
    80002bb0:	01048513          	addi	a0,s1,16
    80002bb4:	2d4010ef          	jal	80003e88 <acquiresleep>
      return b;
    80002bb8:	a889                	j	80002c0a <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002bba:	0001e497          	auipc	s1,0x1e
    80002bbe:	a464b483          	ld	s1,-1466(s1) # 80020600 <bcache+0x82b0>
    80002bc2:	0001e797          	auipc	a5,0x1e
    80002bc6:	9f678793          	addi	a5,a5,-1546 # 800205b8 <bcache+0x8268>
    80002bca:	00f48863          	beq	s1,a5,80002bda <bread+0x84>
    80002bce:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80002bd0:	40bc                	lw	a5,64(s1)
    80002bd2:	cb91                	beqz	a5,80002be6 <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002bd4:	64a4                	ld	s1,72(s1)
    80002bd6:	fee49de3          	bne	s1,a4,80002bd0 <bread+0x7a>
  panic("bget: no buffers");
    80002bda:	00004517          	auipc	a0,0x4
    80002bde:	7f650513          	addi	a0,a0,2038 # 800073d0 <etext+0x3d0>
    80002be2:	bfffd0ef          	jal	800007e0 <panic>
      b->dev = dev;
    80002be6:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002bea:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002bee:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002bf2:	4785                	li	a5,1
    80002bf4:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002bf6:	00015517          	auipc	a0,0x15
    80002bfa:	75a50513          	addi	a0,a0,1882 # 80018350 <bcache>
    80002bfe:	868fe0ef          	jal	80000c66 <release>
      acquiresleep(&b->lock);
    80002c02:	01048513          	addi	a0,s1,16
    80002c06:	282010ef          	jal	80003e88 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002c0a:	409c                	lw	a5,0(s1)
    80002c0c:	cb89                	beqz	a5,80002c1e <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002c0e:	8526                	mv	a0,s1
    80002c10:	70a2                	ld	ra,40(sp)
    80002c12:	7402                	ld	s0,32(sp)
    80002c14:	64e2                	ld	s1,24(sp)
    80002c16:	6942                	ld	s2,16(sp)
    80002c18:	69a2                	ld	s3,8(sp)
    80002c1a:	6145                	addi	sp,sp,48
    80002c1c:	8082                	ret
    virtio_disk_rw(b, 0);
    80002c1e:	4581                	li	a1,0
    80002c20:	8526                	mv	a0,s1
    80002c22:	2ff020ef          	jal	80005720 <virtio_disk_rw>
    b->valid = 1;
    80002c26:	4785                	li	a5,1
    80002c28:	c09c                	sw	a5,0(s1)
  return b;
    80002c2a:	b7d5                	j	80002c0e <bread+0xb8>

0000000080002c2c <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002c2c:	1101                	addi	sp,sp,-32
    80002c2e:	ec06                	sd	ra,24(sp)
    80002c30:	e822                	sd	s0,16(sp)
    80002c32:	e426                	sd	s1,8(sp)
    80002c34:	1000                	addi	s0,sp,32
    80002c36:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002c38:	0541                	addi	a0,a0,16
    80002c3a:	2cc010ef          	jal	80003f06 <holdingsleep>
    80002c3e:	c911                	beqz	a0,80002c52 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002c40:	4585                	li	a1,1
    80002c42:	8526                	mv	a0,s1
    80002c44:	2dd020ef          	jal	80005720 <virtio_disk_rw>
}
    80002c48:	60e2                	ld	ra,24(sp)
    80002c4a:	6442                	ld	s0,16(sp)
    80002c4c:	64a2                	ld	s1,8(sp)
    80002c4e:	6105                	addi	sp,sp,32
    80002c50:	8082                	ret
    panic("bwrite");
    80002c52:	00004517          	auipc	a0,0x4
    80002c56:	79650513          	addi	a0,a0,1942 # 800073e8 <etext+0x3e8>
    80002c5a:	b87fd0ef          	jal	800007e0 <panic>

0000000080002c5e <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002c5e:	1101                	addi	sp,sp,-32
    80002c60:	ec06                	sd	ra,24(sp)
    80002c62:	e822                	sd	s0,16(sp)
    80002c64:	e426                	sd	s1,8(sp)
    80002c66:	e04a                	sd	s2,0(sp)
    80002c68:	1000                	addi	s0,sp,32
    80002c6a:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002c6c:	01050913          	addi	s2,a0,16
    80002c70:	854a                	mv	a0,s2
    80002c72:	294010ef          	jal	80003f06 <holdingsleep>
    80002c76:	c135                	beqz	a0,80002cda <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80002c78:	854a                	mv	a0,s2
    80002c7a:	254010ef          	jal	80003ece <releasesleep>

  acquire(&bcache.lock);
    80002c7e:	00015517          	auipc	a0,0x15
    80002c82:	6d250513          	addi	a0,a0,1746 # 80018350 <bcache>
    80002c86:	f49fd0ef          	jal	80000bce <acquire>
  b->refcnt--;
    80002c8a:	40bc                	lw	a5,64(s1)
    80002c8c:	37fd                	addiw	a5,a5,-1
    80002c8e:	0007871b          	sext.w	a4,a5
    80002c92:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002c94:	e71d                	bnez	a4,80002cc2 <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002c96:	68b8                	ld	a4,80(s1)
    80002c98:	64bc                	ld	a5,72(s1)
    80002c9a:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002c9c:	68b8                	ld	a4,80(s1)
    80002c9e:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002ca0:	0001d797          	auipc	a5,0x1d
    80002ca4:	6b078793          	addi	a5,a5,1712 # 80020350 <bcache+0x8000>
    80002ca8:	2b87b703          	ld	a4,696(a5)
    80002cac:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002cae:	0001e717          	auipc	a4,0x1e
    80002cb2:	90a70713          	addi	a4,a4,-1782 # 800205b8 <bcache+0x8268>
    80002cb6:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002cb8:	2b87b703          	ld	a4,696(a5)
    80002cbc:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002cbe:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80002cc2:	00015517          	auipc	a0,0x15
    80002cc6:	68e50513          	addi	a0,a0,1678 # 80018350 <bcache>
    80002cca:	f9dfd0ef          	jal	80000c66 <release>
}
    80002cce:	60e2                	ld	ra,24(sp)
    80002cd0:	6442                	ld	s0,16(sp)
    80002cd2:	64a2                	ld	s1,8(sp)
    80002cd4:	6902                	ld	s2,0(sp)
    80002cd6:	6105                	addi	sp,sp,32
    80002cd8:	8082                	ret
    panic("brelse");
    80002cda:	00004517          	auipc	a0,0x4
    80002cde:	71650513          	addi	a0,a0,1814 # 800073f0 <etext+0x3f0>
    80002ce2:	afffd0ef          	jal	800007e0 <panic>

0000000080002ce6 <bpin>:

void
bpin(struct buf *b) {
    80002ce6:	1101                	addi	sp,sp,-32
    80002ce8:	ec06                	sd	ra,24(sp)
    80002cea:	e822                	sd	s0,16(sp)
    80002cec:	e426                	sd	s1,8(sp)
    80002cee:	1000                	addi	s0,sp,32
    80002cf0:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002cf2:	00015517          	auipc	a0,0x15
    80002cf6:	65e50513          	addi	a0,a0,1630 # 80018350 <bcache>
    80002cfa:	ed5fd0ef          	jal	80000bce <acquire>
  b->refcnt++;
    80002cfe:	40bc                	lw	a5,64(s1)
    80002d00:	2785                	addiw	a5,a5,1
    80002d02:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002d04:	00015517          	auipc	a0,0x15
    80002d08:	64c50513          	addi	a0,a0,1612 # 80018350 <bcache>
    80002d0c:	f5bfd0ef          	jal	80000c66 <release>
}
    80002d10:	60e2                	ld	ra,24(sp)
    80002d12:	6442                	ld	s0,16(sp)
    80002d14:	64a2                	ld	s1,8(sp)
    80002d16:	6105                	addi	sp,sp,32
    80002d18:	8082                	ret

0000000080002d1a <bunpin>:

void
bunpin(struct buf *b) {
    80002d1a:	1101                	addi	sp,sp,-32
    80002d1c:	ec06                	sd	ra,24(sp)
    80002d1e:	e822                	sd	s0,16(sp)
    80002d20:	e426                	sd	s1,8(sp)
    80002d22:	1000                	addi	s0,sp,32
    80002d24:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002d26:	00015517          	auipc	a0,0x15
    80002d2a:	62a50513          	addi	a0,a0,1578 # 80018350 <bcache>
    80002d2e:	ea1fd0ef          	jal	80000bce <acquire>
  b->refcnt--;
    80002d32:	40bc                	lw	a5,64(s1)
    80002d34:	37fd                	addiw	a5,a5,-1
    80002d36:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002d38:	00015517          	auipc	a0,0x15
    80002d3c:	61850513          	addi	a0,a0,1560 # 80018350 <bcache>
    80002d40:	f27fd0ef          	jal	80000c66 <release>
}
    80002d44:	60e2                	ld	ra,24(sp)
    80002d46:	6442                	ld	s0,16(sp)
    80002d48:	64a2                	ld	s1,8(sp)
    80002d4a:	6105                	addi	sp,sp,32
    80002d4c:	8082                	ret

0000000080002d4e <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002d4e:	1101                	addi	sp,sp,-32
    80002d50:	ec06                	sd	ra,24(sp)
    80002d52:	e822                	sd	s0,16(sp)
    80002d54:	e426                	sd	s1,8(sp)
    80002d56:	e04a                	sd	s2,0(sp)
    80002d58:	1000                	addi	s0,sp,32
    80002d5a:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002d5c:	00d5d59b          	srliw	a1,a1,0xd
    80002d60:	0001e797          	auipc	a5,0x1e
    80002d64:	ccc7a783          	lw	a5,-820(a5) # 80020a2c <sb+0x1c>
    80002d68:	9dbd                	addw	a1,a1,a5
    80002d6a:	dedff0ef          	jal	80002b56 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002d6e:	0074f713          	andi	a4,s1,7
    80002d72:	4785                	li	a5,1
    80002d74:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    80002d78:	14ce                	slli	s1,s1,0x33
    80002d7a:	90d9                	srli	s1,s1,0x36
    80002d7c:	00950733          	add	a4,a0,s1
    80002d80:	05874703          	lbu	a4,88(a4)
    80002d84:	00e7f6b3          	and	a3,a5,a4
    80002d88:	c29d                	beqz	a3,80002dae <bfree+0x60>
    80002d8a:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80002d8c:	94aa                	add	s1,s1,a0
    80002d8e:	fff7c793          	not	a5,a5
    80002d92:	8f7d                	and	a4,a4,a5
    80002d94:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80002d98:	7f9000ef          	jal	80003d90 <log_write>
  brelse(bp);
    80002d9c:	854a                	mv	a0,s2
    80002d9e:	ec1ff0ef          	jal	80002c5e <brelse>
}
    80002da2:	60e2                	ld	ra,24(sp)
    80002da4:	6442                	ld	s0,16(sp)
    80002da6:	64a2                	ld	s1,8(sp)
    80002da8:	6902                	ld	s2,0(sp)
    80002daa:	6105                	addi	sp,sp,32
    80002dac:	8082                	ret
    panic("freeing free block");
    80002dae:	00004517          	auipc	a0,0x4
    80002db2:	64a50513          	addi	a0,a0,1610 # 800073f8 <etext+0x3f8>
    80002db6:	a2bfd0ef          	jal	800007e0 <panic>

0000000080002dba <balloc>:
{
    80002dba:	711d                	addi	sp,sp,-96
    80002dbc:	ec86                	sd	ra,88(sp)
    80002dbe:	e8a2                	sd	s0,80(sp)
    80002dc0:	e4a6                	sd	s1,72(sp)
    80002dc2:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80002dc4:	0001e797          	auipc	a5,0x1e
    80002dc8:	c507a783          	lw	a5,-944(a5) # 80020a14 <sb+0x4>
    80002dcc:	0e078f63          	beqz	a5,80002eca <balloc+0x110>
    80002dd0:	e0ca                	sd	s2,64(sp)
    80002dd2:	fc4e                	sd	s3,56(sp)
    80002dd4:	f852                	sd	s4,48(sp)
    80002dd6:	f456                	sd	s5,40(sp)
    80002dd8:	f05a                	sd	s6,32(sp)
    80002dda:	ec5e                	sd	s7,24(sp)
    80002ddc:	e862                	sd	s8,16(sp)
    80002dde:	e466                	sd	s9,8(sp)
    80002de0:	8baa                	mv	s7,a0
    80002de2:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80002de4:	0001eb17          	auipc	s6,0x1e
    80002de8:	c2cb0b13          	addi	s6,s6,-980 # 80020a10 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002dec:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    80002dee:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002df0:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80002df2:	6c89                	lui	s9,0x2
    80002df4:	a0b5                	j	80002e60 <balloc+0xa6>
        bp->data[bi/8] |= m;  // Mark block in use.
    80002df6:	97ca                	add	a5,a5,s2
    80002df8:	8e55                	or	a2,a2,a3
    80002dfa:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80002dfe:	854a                	mv	a0,s2
    80002e00:	791000ef          	jal	80003d90 <log_write>
        brelse(bp);
    80002e04:	854a                	mv	a0,s2
    80002e06:	e59ff0ef          	jal	80002c5e <brelse>
  bp = bread(dev, bno);
    80002e0a:	85a6                	mv	a1,s1
    80002e0c:	855e                	mv	a0,s7
    80002e0e:	d49ff0ef          	jal	80002b56 <bread>
    80002e12:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002e14:	40000613          	li	a2,1024
    80002e18:	4581                	li	a1,0
    80002e1a:	05850513          	addi	a0,a0,88
    80002e1e:	e85fd0ef          	jal	80000ca2 <memset>
  log_write(bp);
    80002e22:	854a                	mv	a0,s2
    80002e24:	76d000ef          	jal	80003d90 <log_write>
  brelse(bp);
    80002e28:	854a                	mv	a0,s2
    80002e2a:	e35ff0ef          	jal	80002c5e <brelse>
}
    80002e2e:	6906                	ld	s2,64(sp)
    80002e30:	79e2                	ld	s3,56(sp)
    80002e32:	7a42                	ld	s4,48(sp)
    80002e34:	7aa2                	ld	s5,40(sp)
    80002e36:	7b02                	ld	s6,32(sp)
    80002e38:	6be2                	ld	s7,24(sp)
    80002e3a:	6c42                	ld	s8,16(sp)
    80002e3c:	6ca2                	ld	s9,8(sp)
}
    80002e3e:	8526                	mv	a0,s1
    80002e40:	60e6                	ld	ra,88(sp)
    80002e42:	6446                	ld	s0,80(sp)
    80002e44:	64a6                	ld	s1,72(sp)
    80002e46:	6125                	addi	sp,sp,96
    80002e48:	8082                	ret
    brelse(bp);
    80002e4a:	854a                	mv	a0,s2
    80002e4c:	e13ff0ef          	jal	80002c5e <brelse>
  for(b = 0; b < sb.size; b += BPB){
    80002e50:	015c87bb          	addw	a5,s9,s5
    80002e54:	00078a9b          	sext.w	s5,a5
    80002e58:	004b2703          	lw	a4,4(s6)
    80002e5c:	04eaff63          	bgeu	s5,a4,80002eba <balloc+0x100>
    bp = bread(dev, BBLOCK(b, sb));
    80002e60:	41fad79b          	sraiw	a5,s5,0x1f
    80002e64:	0137d79b          	srliw	a5,a5,0x13
    80002e68:	015787bb          	addw	a5,a5,s5
    80002e6c:	40d7d79b          	sraiw	a5,a5,0xd
    80002e70:	01cb2583          	lw	a1,28(s6)
    80002e74:	9dbd                	addw	a1,a1,a5
    80002e76:	855e                	mv	a0,s7
    80002e78:	cdfff0ef          	jal	80002b56 <bread>
    80002e7c:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002e7e:	004b2503          	lw	a0,4(s6)
    80002e82:	000a849b          	sext.w	s1,s5
    80002e86:	8762                	mv	a4,s8
    80002e88:	fca4f1e3          	bgeu	s1,a0,80002e4a <balloc+0x90>
      m = 1 << (bi % 8);
    80002e8c:	00777693          	andi	a3,a4,7
    80002e90:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80002e94:	41f7579b          	sraiw	a5,a4,0x1f
    80002e98:	01d7d79b          	srliw	a5,a5,0x1d
    80002e9c:	9fb9                	addw	a5,a5,a4
    80002e9e:	4037d79b          	sraiw	a5,a5,0x3
    80002ea2:	00f90633          	add	a2,s2,a5
    80002ea6:	05864603          	lbu	a2,88(a2)
    80002eaa:	00c6f5b3          	and	a1,a3,a2
    80002eae:	d5a1                	beqz	a1,80002df6 <balloc+0x3c>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002eb0:	2705                	addiw	a4,a4,1
    80002eb2:	2485                	addiw	s1,s1,1
    80002eb4:	fd471ae3          	bne	a4,s4,80002e88 <balloc+0xce>
    80002eb8:	bf49                	j	80002e4a <balloc+0x90>
    80002eba:	6906                	ld	s2,64(sp)
    80002ebc:	79e2                	ld	s3,56(sp)
    80002ebe:	7a42                	ld	s4,48(sp)
    80002ec0:	7aa2                	ld	s5,40(sp)
    80002ec2:	7b02                	ld	s6,32(sp)
    80002ec4:	6be2                	ld	s7,24(sp)
    80002ec6:	6c42                	ld	s8,16(sp)
    80002ec8:	6ca2                	ld	s9,8(sp)
  printf("balloc: out of blocks\n");
    80002eca:	00004517          	auipc	a0,0x4
    80002ece:	54650513          	addi	a0,a0,1350 # 80007410 <etext+0x410>
    80002ed2:	e28fd0ef          	jal	800004fa <printf>
  return 0;
    80002ed6:	4481                	li	s1,0
    80002ed8:	b79d                	j	80002e3e <balloc+0x84>

0000000080002eda <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80002eda:	7179                	addi	sp,sp,-48
    80002edc:	f406                	sd	ra,40(sp)
    80002ede:	f022                	sd	s0,32(sp)
    80002ee0:	ec26                	sd	s1,24(sp)
    80002ee2:	e84a                	sd	s2,16(sp)
    80002ee4:	e44e                	sd	s3,8(sp)
    80002ee6:	1800                	addi	s0,sp,48
    80002ee8:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80002eea:	47ad                	li	a5,11
    80002eec:	02b7e663          	bltu	a5,a1,80002f18 <bmap+0x3e>
    if((addr = ip->addrs[bn]) == 0){
    80002ef0:	02059793          	slli	a5,a1,0x20
    80002ef4:	01e7d593          	srli	a1,a5,0x1e
    80002ef8:	00b504b3          	add	s1,a0,a1
    80002efc:	0504a903          	lw	s2,80(s1)
    80002f00:	06091a63          	bnez	s2,80002f74 <bmap+0x9a>
      addr = balloc(ip->dev);
    80002f04:	4108                	lw	a0,0(a0)
    80002f06:	eb5ff0ef          	jal	80002dba <balloc>
    80002f0a:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80002f0e:	06090363          	beqz	s2,80002f74 <bmap+0x9a>
        return 0;
      ip->addrs[bn] = addr;
    80002f12:	0524a823          	sw	s2,80(s1)
    80002f16:	a8b9                	j	80002f74 <bmap+0x9a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80002f18:	ff45849b          	addiw	s1,a1,-12
    80002f1c:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    80002f20:	0ff00793          	li	a5,255
    80002f24:	06e7ee63          	bltu	a5,a4,80002fa0 <bmap+0xc6>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    80002f28:	08052903          	lw	s2,128(a0)
    80002f2c:	00091d63          	bnez	s2,80002f46 <bmap+0x6c>
      addr = balloc(ip->dev);
    80002f30:	4108                	lw	a0,0(a0)
    80002f32:	e89ff0ef          	jal	80002dba <balloc>
    80002f36:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80002f3a:	02090d63          	beqz	s2,80002f74 <bmap+0x9a>
    80002f3e:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80002f40:	0929a023          	sw	s2,128(s3)
    80002f44:	a011                	j	80002f48 <bmap+0x6e>
    80002f46:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80002f48:	85ca                	mv	a1,s2
    80002f4a:	0009a503          	lw	a0,0(s3)
    80002f4e:	c09ff0ef          	jal	80002b56 <bread>
    80002f52:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    80002f54:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    80002f58:	02049713          	slli	a4,s1,0x20
    80002f5c:	01e75593          	srli	a1,a4,0x1e
    80002f60:	00b784b3          	add	s1,a5,a1
    80002f64:	0004a903          	lw	s2,0(s1)
    80002f68:	00090e63          	beqz	s2,80002f84 <bmap+0xaa>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80002f6c:	8552                	mv	a0,s4
    80002f6e:	cf1ff0ef          	jal	80002c5e <brelse>
    return addr;
    80002f72:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80002f74:	854a                	mv	a0,s2
    80002f76:	70a2                	ld	ra,40(sp)
    80002f78:	7402                	ld	s0,32(sp)
    80002f7a:	64e2                	ld	s1,24(sp)
    80002f7c:	6942                	ld	s2,16(sp)
    80002f7e:	69a2                	ld	s3,8(sp)
    80002f80:	6145                	addi	sp,sp,48
    80002f82:	8082                	ret
      addr = balloc(ip->dev);
    80002f84:	0009a503          	lw	a0,0(s3)
    80002f88:	e33ff0ef          	jal	80002dba <balloc>
    80002f8c:	0005091b          	sext.w	s2,a0
      if(addr){
    80002f90:	fc090ee3          	beqz	s2,80002f6c <bmap+0x92>
        a[bn] = addr;
    80002f94:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    80002f98:	8552                	mv	a0,s4
    80002f9a:	5f7000ef          	jal	80003d90 <log_write>
    80002f9e:	b7f9                	j	80002f6c <bmap+0x92>
    80002fa0:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80002fa2:	00004517          	auipc	a0,0x4
    80002fa6:	48650513          	addi	a0,a0,1158 # 80007428 <etext+0x428>
    80002faa:	837fd0ef          	jal	800007e0 <panic>

0000000080002fae <iget>:
{
    80002fae:	7179                	addi	sp,sp,-48
    80002fb0:	f406                	sd	ra,40(sp)
    80002fb2:	f022                	sd	s0,32(sp)
    80002fb4:	ec26                	sd	s1,24(sp)
    80002fb6:	e84a                	sd	s2,16(sp)
    80002fb8:	e44e                	sd	s3,8(sp)
    80002fba:	e052                	sd	s4,0(sp)
    80002fbc:	1800                	addi	s0,sp,48
    80002fbe:	89aa                	mv	s3,a0
    80002fc0:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80002fc2:	0001e517          	auipc	a0,0x1e
    80002fc6:	a6e50513          	addi	a0,a0,-1426 # 80020a30 <itable>
    80002fca:	c05fd0ef          	jal	80000bce <acquire>
  empty = 0;
    80002fce:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80002fd0:	0001e497          	auipc	s1,0x1e
    80002fd4:	a7848493          	addi	s1,s1,-1416 # 80020a48 <itable+0x18>
    80002fd8:	0001f697          	auipc	a3,0x1f
    80002fdc:	50068693          	addi	a3,a3,1280 # 800224d8 <log>
    80002fe0:	a039                	j	80002fee <iget+0x40>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80002fe2:	02090963          	beqz	s2,80003014 <iget+0x66>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80002fe6:	08848493          	addi	s1,s1,136
    80002fea:	02d48863          	beq	s1,a3,8000301a <iget+0x6c>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    80002fee:	449c                	lw	a5,8(s1)
    80002ff0:	fef059e3          	blez	a5,80002fe2 <iget+0x34>
    80002ff4:	4098                	lw	a4,0(s1)
    80002ff6:	ff3716e3          	bne	a4,s3,80002fe2 <iget+0x34>
    80002ffa:	40d8                	lw	a4,4(s1)
    80002ffc:	ff4713e3          	bne	a4,s4,80002fe2 <iget+0x34>
      ip->ref++;
    80003000:	2785                	addiw	a5,a5,1
    80003002:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80003004:	0001e517          	auipc	a0,0x1e
    80003008:	a2c50513          	addi	a0,a0,-1492 # 80020a30 <itable>
    8000300c:	c5bfd0ef          	jal	80000c66 <release>
      return ip;
    80003010:	8926                	mv	s2,s1
    80003012:	a02d                	j	8000303c <iget+0x8e>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80003014:	fbe9                	bnez	a5,80002fe6 <iget+0x38>
      empty = ip;
    80003016:	8926                	mv	s2,s1
    80003018:	b7f9                	j	80002fe6 <iget+0x38>
  if(empty == 0)
    8000301a:	02090a63          	beqz	s2,8000304e <iget+0xa0>
  ip->dev = dev;
    8000301e:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80003022:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    80003026:	4785                	li	a5,1
    80003028:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    8000302c:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    80003030:	0001e517          	auipc	a0,0x1e
    80003034:	a0050513          	addi	a0,a0,-1536 # 80020a30 <itable>
    80003038:	c2ffd0ef          	jal	80000c66 <release>
}
    8000303c:	854a                	mv	a0,s2
    8000303e:	70a2                	ld	ra,40(sp)
    80003040:	7402                	ld	s0,32(sp)
    80003042:	64e2                	ld	s1,24(sp)
    80003044:	6942                	ld	s2,16(sp)
    80003046:	69a2                	ld	s3,8(sp)
    80003048:	6a02                	ld	s4,0(sp)
    8000304a:	6145                	addi	sp,sp,48
    8000304c:	8082                	ret
    panic("iget: no inodes");
    8000304e:	00004517          	auipc	a0,0x4
    80003052:	3f250513          	addi	a0,a0,1010 # 80007440 <etext+0x440>
    80003056:	f8afd0ef          	jal	800007e0 <panic>

000000008000305a <iinit>:
{
    8000305a:	7179                	addi	sp,sp,-48
    8000305c:	f406                	sd	ra,40(sp)
    8000305e:	f022                	sd	s0,32(sp)
    80003060:	ec26                	sd	s1,24(sp)
    80003062:	e84a                	sd	s2,16(sp)
    80003064:	e44e                	sd	s3,8(sp)
    80003066:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003068:	00004597          	auipc	a1,0x4
    8000306c:	3e858593          	addi	a1,a1,1000 # 80007450 <etext+0x450>
    80003070:	0001e517          	auipc	a0,0x1e
    80003074:	9c050513          	addi	a0,a0,-1600 # 80020a30 <itable>
    80003078:	ad7fd0ef          	jal	80000b4e <initlock>
  for(i = 0; i < NINODE; i++) {
    8000307c:	0001e497          	auipc	s1,0x1e
    80003080:	9dc48493          	addi	s1,s1,-1572 # 80020a58 <itable+0x28>
    80003084:	0001f997          	auipc	s3,0x1f
    80003088:	46498993          	addi	s3,s3,1124 # 800224e8 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    8000308c:	00004917          	auipc	s2,0x4
    80003090:	3cc90913          	addi	s2,s2,972 # 80007458 <etext+0x458>
    80003094:	85ca                	mv	a1,s2
    80003096:	8526                	mv	a0,s1
    80003098:	5bb000ef          	jal	80003e52 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    8000309c:	08848493          	addi	s1,s1,136
    800030a0:	ff349ae3          	bne	s1,s3,80003094 <iinit+0x3a>
}
    800030a4:	70a2                	ld	ra,40(sp)
    800030a6:	7402                	ld	s0,32(sp)
    800030a8:	64e2                	ld	s1,24(sp)
    800030aa:	6942                	ld	s2,16(sp)
    800030ac:	69a2                	ld	s3,8(sp)
    800030ae:	6145                	addi	sp,sp,48
    800030b0:	8082                	ret

00000000800030b2 <ialloc>:
{
    800030b2:	7139                	addi	sp,sp,-64
    800030b4:	fc06                	sd	ra,56(sp)
    800030b6:	f822                	sd	s0,48(sp)
    800030b8:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    800030ba:	0001e717          	auipc	a4,0x1e
    800030be:	96272703          	lw	a4,-1694(a4) # 80020a1c <sb+0xc>
    800030c2:	4785                	li	a5,1
    800030c4:	06e7f063          	bgeu	a5,a4,80003124 <ialloc+0x72>
    800030c8:	f426                	sd	s1,40(sp)
    800030ca:	f04a                	sd	s2,32(sp)
    800030cc:	ec4e                	sd	s3,24(sp)
    800030ce:	e852                	sd	s4,16(sp)
    800030d0:	e456                	sd	s5,8(sp)
    800030d2:	e05a                	sd	s6,0(sp)
    800030d4:	8aaa                	mv	s5,a0
    800030d6:	8b2e                	mv	s6,a1
    800030d8:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    800030da:	0001ea17          	auipc	s4,0x1e
    800030de:	936a0a13          	addi	s4,s4,-1738 # 80020a10 <sb>
    800030e2:	00495593          	srli	a1,s2,0x4
    800030e6:	018a2783          	lw	a5,24(s4)
    800030ea:	9dbd                	addw	a1,a1,a5
    800030ec:	8556                	mv	a0,s5
    800030ee:	a69ff0ef          	jal	80002b56 <bread>
    800030f2:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    800030f4:	05850993          	addi	s3,a0,88
    800030f8:	00f97793          	andi	a5,s2,15
    800030fc:	079a                	slli	a5,a5,0x6
    800030fe:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    80003100:	00099783          	lh	a5,0(s3)
    80003104:	cb9d                	beqz	a5,8000313a <ialloc+0x88>
    brelse(bp);
    80003106:	b59ff0ef          	jal	80002c5e <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    8000310a:	0905                	addi	s2,s2,1
    8000310c:	00ca2703          	lw	a4,12(s4)
    80003110:	0009079b          	sext.w	a5,s2
    80003114:	fce7e7e3          	bltu	a5,a4,800030e2 <ialloc+0x30>
    80003118:	74a2                	ld	s1,40(sp)
    8000311a:	7902                	ld	s2,32(sp)
    8000311c:	69e2                	ld	s3,24(sp)
    8000311e:	6a42                	ld	s4,16(sp)
    80003120:	6aa2                	ld	s5,8(sp)
    80003122:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    80003124:	00004517          	auipc	a0,0x4
    80003128:	33c50513          	addi	a0,a0,828 # 80007460 <etext+0x460>
    8000312c:	bcefd0ef          	jal	800004fa <printf>
  return 0;
    80003130:	4501                	li	a0,0
}
    80003132:	70e2                	ld	ra,56(sp)
    80003134:	7442                	ld	s0,48(sp)
    80003136:	6121                	addi	sp,sp,64
    80003138:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    8000313a:	04000613          	li	a2,64
    8000313e:	4581                	li	a1,0
    80003140:	854e                	mv	a0,s3
    80003142:	b61fd0ef          	jal	80000ca2 <memset>
      dip->type = type;
    80003146:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    8000314a:	8526                	mv	a0,s1
    8000314c:	445000ef          	jal	80003d90 <log_write>
      brelse(bp);
    80003150:	8526                	mv	a0,s1
    80003152:	b0dff0ef          	jal	80002c5e <brelse>
      return iget(dev, inum);
    80003156:	0009059b          	sext.w	a1,s2
    8000315a:	8556                	mv	a0,s5
    8000315c:	e53ff0ef          	jal	80002fae <iget>
    80003160:	74a2                	ld	s1,40(sp)
    80003162:	7902                	ld	s2,32(sp)
    80003164:	69e2                	ld	s3,24(sp)
    80003166:	6a42                	ld	s4,16(sp)
    80003168:	6aa2                	ld	s5,8(sp)
    8000316a:	6b02                	ld	s6,0(sp)
    8000316c:	b7d9                	j	80003132 <ialloc+0x80>

000000008000316e <iupdate>:
{
    8000316e:	1101                	addi	sp,sp,-32
    80003170:	ec06                	sd	ra,24(sp)
    80003172:	e822                	sd	s0,16(sp)
    80003174:	e426                	sd	s1,8(sp)
    80003176:	e04a                	sd	s2,0(sp)
    80003178:	1000                	addi	s0,sp,32
    8000317a:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000317c:	415c                	lw	a5,4(a0)
    8000317e:	0047d79b          	srliw	a5,a5,0x4
    80003182:	0001e597          	auipc	a1,0x1e
    80003186:	8a65a583          	lw	a1,-1882(a1) # 80020a28 <sb+0x18>
    8000318a:	9dbd                	addw	a1,a1,a5
    8000318c:	4108                	lw	a0,0(a0)
    8000318e:	9c9ff0ef          	jal	80002b56 <bread>
    80003192:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003194:	05850793          	addi	a5,a0,88
    80003198:	40d8                	lw	a4,4(s1)
    8000319a:	8b3d                	andi	a4,a4,15
    8000319c:	071a                	slli	a4,a4,0x6
    8000319e:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    800031a0:	04449703          	lh	a4,68(s1)
    800031a4:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    800031a8:	04649703          	lh	a4,70(s1)
    800031ac:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    800031b0:	04849703          	lh	a4,72(s1)
    800031b4:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    800031b8:	04a49703          	lh	a4,74(s1)
    800031bc:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800031c0:	44f8                	lw	a4,76(s1)
    800031c2:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800031c4:	03400613          	li	a2,52
    800031c8:	05048593          	addi	a1,s1,80
    800031cc:	00c78513          	addi	a0,a5,12
    800031d0:	b2ffd0ef          	jal	80000cfe <memmove>
  log_write(bp);
    800031d4:	854a                	mv	a0,s2
    800031d6:	3bb000ef          	jal	80003d90 <log_write>
  brelse(bp);
    800031da:	854a                	mv	a0,s2
    800031dc:	a83ff0ef          	jal	80002c5e <brelse>
}
    800031e0:	60e2                	ld	ra,24(sp)
    800031e2:	6442                	ld	s0,16(sp)
    800031e4:	64a2                	ld	s1,8(sp)
    800031e6:	6902                	ld	s2,0(sp)
    800031e8:	6105                	addi	sp,sp,32
    800031ea:	8082                	ret

00000000800031ec <idup>:
{
    800031ec:	1101                	addi	sp,sp,-32
    800031ee:	ec06                	sd	ra,24(sp)
    800031f0:	e822                	sd	s0,16(sp)
    800031f2:	e426                	sd	s1,8(sp)
    800031f4:	1000                	addi	s0,sp,32
    800031f6:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800031f8:	0001e517          	auipc	a0,0x1e
    800031fc:	83850513          	addi	a0,a0,-1992 # 80020a30 <itable>
    80003200:	9cffd0ef          	jal	80000bce <acquire>
  ip->ref++;
    80003204:	449c                	lw	a5,8(s1)
    80003206:	2785                	addiw	a5,a5,1
    80003208:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000320a:	0001e517          	auipc	a0,0x1e
    8000320e:	82650513          	addi	a0,a0,-2010 # 80020a30 <itable>
    80003212:	a55fd0ef          	jal	80000c66 <release>
}
    80003216:	8526                	mv	a0,s1
    80003218:	60e2                	ld	ra,24(sp)
    8000321a:	6442                	ld	s0,16(sp)
    8000321c:	64a2                	ld	s1,8(sp)
    8000321e:	6105                	addi	sp,sp,32
    80003220:	8082                	ret

0000000080003222 <ilock>:
{
    80003222:	1101                	addi	sp,sp,-32
    80003224:	ec06                	sd	ra,24(sp)
    80003226:	e822                	sd	s0,16(sp)
    80003228:	e426                	sd	s1,8(sp)
    8000322a:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    8000322c:	cd19                	beqz	a0,8000324a <ilock+0x28>
    8000322e:	84aa                	mv	s1,a0
    80003230:	451c                	lw	a5,8(a0)
    80003232:	00f05c63          	blez	a5,8000324a <ilock+0x28>
  acquiresleep(&ip->lock);
    80003236:	0541                	addi	a0,a0,16
    80003238:	451000ef          	jal	80003e88 <acquiresleep>
  if(ip->valid == 0){
    8000323c:	40bc                	lw	a5,64(s1)
    8000323e:	cf89                	beqz	a5,80003258 <ilock+0x36>
}
    80003240:	60e2                	ld	ra,24(sp)
    80003242:	6442                	ld	s0,16(sp)
    80003244:	64a2                	ld	s1,8(sp)
    80003246:	6105                	addi	sp,sp,32
    80003248:	8082                	ret
    8000324a:	e04a                	sd	s2,0(sp)
    panic("ilock");
    8000324c:	00004517          	auipc	a0,0x4
    80003250:	22c50513          	addi	a0,a0,556 # 80007478 <etext+0x478>
    80003254:	d8cfd0ef          	jal	800007e0 <panic>
    80003258:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000325a:	40dc                	lw	a5,4(s1)
    8000325c:	0047d79b          	srliw	a5,a5,0x4
    80003260:	0001d597          	auipc	a1,0x1d
    80003264:	7c85a583          	lw	a1,1992(a1) # 80020a28 <sb+0x18>
    80003268:	9dbd                	addw	a1,a1,a5
    8000326a:	4088                	lw	a0,0(s1)
    8000326c:	8ebff0ef          	jal	80002b56 <bread>
    80003270:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003272:	05850593          	addi	a1,a0,88
    80003276:	40dc                	lw	a5,4(s1)
    80003278:	8bbd                	andi	a5,a5,15
    8000327a:	079a                	slli	a5,a5,0x6
    8000327c:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    8000327e:	00059783          	lh	a5,0(a1)
    80003282:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003286:	00259783          	lh	a5,2(a1)
    8000328a:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    8000328e:	00459783          	lh	a5,4(a1)
    80003292:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003296:	00659783          	lh	a5,6(a1)
    8000329a:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    8000329e:	459c                	lw	a5,8(a1)
    800032a0:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    800032a2:	03400613          	li	a2,52
    800032a6:	05b1                	addi	a1,a1,12
    800032a8:	05048513          	addi	a0,s1,80
    800032ac:	a53fd0ef          	jal	80000cfe <memmove>
    brelse(bp);
    800032b0:	854a                	mv	a0,s2
    800032b2:	9adff0ef          	jal	80002c5e <brelse>
    ip->valid = 1;
    800032b6:	4785                	li	a5,1
    800032b8:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    800032ba:	04449783          	lh	a5,68(s1)
    800032be:	c399                	beqz	a5,800032c4 <ilock+0xa2>
    800032c0:	6902                	ld	s2,0(sp)
    800032c2:	bfbd                	j	80003240 <ilock+0x1e>
      panic("ilock: no type");
    800032c4:	00004517          	auipc	a0,0x4
    800032c8:	1bc50513          	addi	a0,a0,444 # 80007480 <etext+0x480>
    800032cc:	d14fd0ef          	jal	800007e0 <panic>

00000000800032d0 <iunlock>:
{
    800032d0:	1101                	addi	sp,sp,-32
    800032d2:	ec06                	sd	ra,24(sp)
    800032d4:	e822                	sd	s0,16(sp)
    800032d6:	e426                	sd	s1,8(sp)
    800032d8:	e04a                	sd	s2,0(sp)
    800032da:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800032dc:	c505                	beqz	a0,80003304 <iunlock+0x34>
    800032de:	84aa                	mv	s1,a0
    800032e0:	01050913          	addi	s2,a0,16
    800032e4:	854a                	mv	a0,s2
    800032e6:	421000ef          	jal	80003f06 <holdingsleep>
    800032ea:	cd09                	beqz	a0,80003304 <iunlock+0x34>
    800032ec:	449c                	lw	a5,8(s1)
    800032ee:	00f05b63          	blez	a5,80003304 <iunlock+0x34>
  releasesleep(&ip->lock);
    800032f2:	854a                	mv	a0,s2
    800032f4:	3db000ef          	jal	80003ece <releasesleep>
}
    800032f8:	60e2                	ld	ra,24(sp)
    800032fa:	6442                	ld	s0,16(sp)
    800032fc:	64a2                	ld	s1,8(sp)
    800032fe:	6902                	ld	s2,0(sp)
    80003300:	6105                	addi	sp,sp,32
    80003302:	8082                	ret
    panic("iunlock");
    80003304:	00004517          	auipc	a0,0x4
    80003308:	18c50513          	addi	a0,a0,396 # 80007490 <etext+0x490>
    8000330c:	cd4fd0ef          	jal	800007e0 <panic>

0000000080003310 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003310:	7179                	addi	sp,sp,-48
    80003312:	f406                	sd	ra,40(sp)
    80003314:	f022                	sd	s0,32(sp)
    80003316:	ec26                	sd	s1,24(sp)
    80003318:	e84a                	sd	s2,16(sp)
    8000331a:	e44e                	sd	s3,8(sp)
    8000331c:	1800                	addi	s0,sp,48
    8000331e:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80003320:	05050493          	addi	s1,a0,80
    80003324:	08050913          	addi	s2,a0,128
    80003328:	a021                	j	80003330 <itrunc+0x20>
    8000332a:	0491                	addi	s1,s1,4
    8000332c:	01248b63          	beq	s1,s2,80003342 <itrunc+0x32>
    if(ip->addrs[i]){
    80003330:	408c                	lw	a1,0(s1)
    80003332:	dde5                	beqz	a1,8000332a <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80003334:	0009a503          	lw	a0,0(s3)
    80003338:	a17ff0ef          	jal	80002d4e <bfree>
      ip->addrs[i] = 0;
    8000333c:	0004a023          	sw	zero,0(s1)
    80003340:	b7ed                	j	8000332a <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    80003342:	0809a583          	lw	a1,128(s3)
    80003346:	ed89                	bnez	a1,80003360 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003348:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    8000334c:	854e                	mv	a0,s3
    8000334e:	e21ff0ef          	jal	8000316e <iupdate>
}
    80003352:	70a2                	ld	ra,40(sp)
    80003354:	7402                	ld	s0,32(sp)
    80003356:	64e2                	ld	s1,24(sp)
    80003358:	6942                	ld	s2,16(sp)
    8000335a:	69a2                	ld	s3,8(sp)
    8000335c:	6145                	addi	sp,sp,48
    8000335e:	8082                	ret
    80003360:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003362:	0009a503          	lw	a0,0(s3)
    80003366:	ff0ff0ef          	jal	80002b56 <bread>
    8000336a:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    8000336c:	05850493          	addi	s1,a0,88
    80003370:	45850913          	addi	s2,a0,1112
    80003374:	a021                	j	8000337c <itrunc+0x6c>
    80003376:	0491                	addi	s1,s1,4
    80003378:	01248963          	beq	s1,s2,8000338a <itrunc+0x7a>
      if(a[j])
    8000337c:	408c                	lw	a1,0(s1)
    8000337e:	dde5                	beqz	a1,80003376 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003380:	0009a503          	lw	a0,0(s3)
    80003384:	9cbff0ef          	jal	80002d4e <bfree>
    80003388:	b7fd                	j	80003376 <itrunc+0x66>
    brelse(bp);
    8000338a:	8552                	mv	a0,s4
    8000338c:	8d3ff0ef          	jal	80002c5e <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003390:	0809a583          	lw	a1,128(s3)
    80003394:	0009a503          	lw	a0,0(s3)
    80003398:	9b7ff0ef          	jal	80002d4e <bfree>
    ip->addrs[NDIRECT] = 0;
    8000339c:	0809a023          	sw	zero,128(s3)
    800033a0:	6a02                	ld	s4,0(sp)
    800033a2:	b75d                	j	80003348 <itrunc+0x38>

00000000800033a4 <iput>:
{
    800033a4:	1101                	addi	sp,sp,-32
    800033a6:	ec06                	sd	ra,24(sp)
    800033a8:	e822                	sd	s0,16(sp)
    800033aa:	e426                	sd	s1,8(sp)
    800033ac:	1000                	addi	s0,sp,32
    800033ae:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800033b0:	0001d517          	auipc	a0,0x1d
    800033b4:	68050513          	addi	a0,a0,1664 # 80020a30 <itable>
    800033b8:	817fd0ef          	jal	80000bce <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800033bc:	4498                	lw	a4,8(s1)
    800033be:	4785                	li	a5,1
    800033c0:	02f70063          	beq	a4,a5,800033e0 <iput+0x3c>
  ip->ref--;
    800033c4:	449c                	lw	a5,8(s1)
    800033c6:	37fd                	addiw	a5,a5,-1
    800033c8:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800033ca:	0001d517          	auipc	a0,0x1d
    800033ce:	66650513          	addi	a0,a0,1638 # 80020a30 <itable>
    800033d2:	895fd0ef          	jal	80000c66 <release>
}
    800033d6:	60e2                	ld	ra,24(sp)
    800033d8:	6442                	ld	s0,16(sp)
    800033da:	64a2                	ld	s1,8(sp)
    800033dc:	6105                	addi	sp,sp,32
    800033de:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800033e0:	40bc                	lw	a5,64(s1)
    800033e2:	d3ed                	beqz	a5,800033c4 <iput+0x20>
    800033e4:	04a49783          	lh	a5,74(s1)
    800033e8:	fff1                	bnez	a5,800033c4 <iput+0x20>
    800033ea:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    800033ec:	01048913          	addi	s2,s1,16
    800033f0:	854a                	mv	a0,s2
    800033f2:	297000ef          	jal	80003e88 <acquiresleep>
    release(&itable.lock);
    800033f6:	0001d517          	auipc	a0,0x1d
    800033fa:	63a50513          	addi	a0,a0,1594 # 80020a30 <itable>
    800033fe:	869fd0ef          	jal	80000c66 <release>
    itrunc(ip);
    80003402:	8526                	mv	a0,s1
    80003404:	f0dff0ef          	jal	80003310 <itrunc>
    ip->type = 0;
    80003408:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    8000340c:	8526                	mv	a0,s1
    8000340e:	d61ff0ef          	jal	8000316e <iupdate>
    ip->valid = 0;
    80003412:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003416:	854a                	mv	a0,s2
    80003418:	2b7000ef          	jal	80003ece <releasesleep>
    acquire(&itable.lock);
    8000341c:	0001d517          	auipc	a0,0x1d
    80003420:	61450513          	addi	a0,a0,1556 # 80020a30 <itable>
    80003424:	faafd0ef          	jal	80000bce <acquire>
    80003428:	6902                	ld	s2,0(sp)
    8000342a:	bf69                	j	800033c4 <iput+0x20>

000000008000342c <iunlockput>:
{
    8000342c:	1101                	addi	sp,sp,-32
    8000342e:	ec06                	sd	ra,24(sp)
    80003430:	e822                	sd	s0,16(sp)
    80003432:	e426                	sd	s1,8(sp)
    80003434:	1000                	addi	s0,sp,32
    80003436:	84aa                	mv	s1,a0
  iunlock(ip);
    80003438:	e99ff0ef          	jal	800032d0 <iunlock>
  iput(ip);
    8000343c:	8526                	mv	a0,s1
    8000343e:	f67ff0ef          	jal	800033a4 <iput>
}
    80003442:	60e2                	ld	ra,24(sp)
    80003444:	6442                	ld	s0,16(sp)
    80003446:	64a2                	ld	s1,8(sp)
    80003448:	6105                	addi	sp,sp,32
    8000344a:	8082                	ret

000000008000344c <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000344c:	0001d717          	auipc	a4,0x1d
    80003450:	5d072703          	lw	a4,1488(a4) # 80020a1c <sb+0xc>
    80003454:	4785                	li	a5,1
    80003456:	0ae7ff63          	bgeu	a5,a4,80003514 <ireclaim+0xc8>
{
    8000345a:	7139                	addi	sp,sp,-64
    8000345c:	fc06                	sd	ra,56(sp)
    8000345e:	f822                	sd	s0,48(sp)
    80003460:	f426                	sd	s1,40(sp)
    80003462:	f04a                	sd	s2,32(sp)
    80003464:	ec4e                	sd	s3,24(sp)
    80003466:	e852                	sd	s4,16(sp)
    80003468:	e456                	sd	s5,8(sp)
    8000346a:	e05a                	sd	s6,0(sp)
    8000346c:	0080                	addi	s0,sp,64
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000346e:	4485                	li	s1,1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003470:	00050a1b          	sext.w	s4,a0
    80003474:	0001da97          	auipc	s5,0x1d
    80003478:	59ca8a93          	addi	s5,s5,1436 # 80020a10 <sb>
      printf("ireclaim: orphaned inode %d\n", inum);
    8000347c:	00004b17          	auipc	s6,0x4
    80003480:	01cb0b13          	addi	s6,s6,28 # 80007498 <etext+0x498>
    80003484:	a099                	j	800034ca <ireclaim+0x7e>
    80003486:	85ce                	mv	a1,s3
    80003488:	855a                	mv	a0,s6
    8000348a:	870fd0ef          	jal	800004fa <printf>
      ip = iget(dev, inum);
    8000348e:	85ce                	mv	a1,s3
    80003490:	8552                	mv	a0,s4
    80003492:	b1dff0ef          	jal	80002fae <iget>
    80003496:	89aa                	mv	s3,a0
    brelse(bp);
    80003498:	854a                	mv	a0,s2
    8000349a:	fc4ff0ef          	jal	80002c5e <brelse>
    if (ip) {
    8000349e:	00098f63          	beqz	s3,800034bc <ireclaim+0x70>
      begin_op();
    800034a2:	76a000ef          	jal	80003c0c <begin_op>
      ilock(ip);
    800034a6:	854e                	mv	a0,s3
    800034a8:	d7bff0ef          	jal	80003222 <ilock>
      iunlock(ip);
    800034ac:	854e                	mv	a0,s3
    800034ae:	e23ff0ef          	jal	800032d0 <iunlock>
      iput(ip);
    800034b2:	854e                	mv	a0,s3
    800034b4:	ef1ff0ef          	jal	800033a4 <iput>
      end_op();
    800034b8:	7be000ef          	jal	80003c76 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800034bc:	0485                	addi	s1,s1,1
    800034be:	00caa703          	lw	a4,12(s5)
    800034c2:	0004879b          	sext.w	a5,s1
    800034c6:	02e7fd63          	bgeu	a5,a4,80003500 <ireclaim+0xb4>
    800034ca:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800034ce:	0044d593          	srli	a1,s1,0x4
    800034d2:	018aa783          	lw	a5,24(s5)
    800034d6:	9dbd                	addw	a1,a1,a5
    800034d8:	8552                	mv	a0,s4
    800034da:	e7cff0ef          	jal	80002b56 <bread>
    800034de:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800034e0:	05850793          	addi	a5,a0,88
    800034e4:	00f9f713          	andi	a4,s3,15
    800034e8:	071a                	slli	a4,a4,0x6
    800034ea:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) {  // is an orphaned inode
    800034ec:	00079703          	lh	a4,0(a5)
    800034f0:	c701                	beqz	a4,800034f8 <ireclaim+0xac>
    800034f2:	00679783          	lh	a5,6(a5)
    800034f6:	dbc1                	beqz	a5,80003486 <ireclaim+0x3a>
    brelse(bp);
    800034f8:	854a                	mv	a0,s2
    800034fa:	f64ff0ef          	jal	80002c5e <brelse>
    if (ip) {
    800034fe:	bf7d                	j	800034bc <ireclaim+0x70>
}
    80003500:	70e2                	ld	ra,56(sp)
    80003502:	7442                	ld	s0,48(sp)
    80003504:	74a2                	ld	s1,40(sp)
    80003506:	7902                	ld	s2,32(sp)
    80003508:	69e2                	ld	s3,24(sp)
    8000350a:	6a42                	ld	s4,16(sp)
    8000350c:	6aa2                	ld	s5,8(sp)
    8000350e:	6b02                	ld	s6,0(sp)
    80003510:	6121                	addi	sp,sp,64
    80003512:	8082                	ret
    80003514:	8082                	ret

0000000080003516 <fsinit>:
fsinit(int dev) {
    80003516:	7179                	addi	sp,sp,-48
    80003518:	f406                	sd	ra,40(sp)
    8000351a:	f022                	sd	s0,32(sp)
    8000351c:	ec26                	sd	s1,24(sp)
    8000351e:	e84a                	sd	s2,16(sp)
    80003520:	e44e                	sd	s3,8(sp)
    80003522:	1800                	addi	s0,sp,48
    80003524:	84aa                	mv	s1,a0
  bp = bread(dev, 1);
    80003526:	4585                	li	a1,1
    80003528:	e2eff0ef          	jal	80002b56 <bread>
    8000352c:	892a                	mv	s2,a0
  memmove(sb, bp->data, sizeof(*sb));
    8000352e:	0001d997          	auipc	s3,0x1d
    80003532:	4e298993          	addi	s3,s3,1250 # 80020a10 <sb>
    80003536:	02000613          	li	a2,32
    8000353a:	05850593          	addi	a1,a0,88
    8000353e:	854e                	mv	a0,s3
    80003540:	fbefd0ef          	jal	80000cfe <memmove>
  brelse(bp);
    80003544:	854a                	mv	a0,s2
    80003546:	f18ff0ef          	jal	80002c5e <brelse>
  if(sb.magic != FSMAGIC)
    8000354a:	0009a703          	lw	a4,0(s3)
    8000354e:	102037b7          	lui	a5,0x10203
    80003552:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003556:	02f71363          	bne	a4,a5,8000357c <fsinit+0x66>
  initlog(dev, &sb);
    8000355a:	0001d597          	auipc	a1,0x1d
    8000355e:	4b658593          	addi	a1,a1,1206 # 80020a10 <sb>
    80003562:	8526                	mv	a0,s1
    80003564:	62a000ef          	jal	80003b8e <initlog>
  ireclaim(dev);
    80003568:	8526                	mv	a0,s1
    8000356a:	ee3ff0ef          	jal	8000344c <ireclaim>
}
    8000356e:	70a2                	ld	ra,40(sp)
    80003570:	7402                	ld	s0,32(sp)
    80003572:	64e2                	ld	s1,24(sp)
    80003574:	6942                	ld	s2,16(sp)
    80003576:	69a2                	ld	s3,8(sp)
    80003578:	6145                	addi	sp,sp,48
    8000357a:	8082                	ret
    panic("invalid file system");
    8000357c:	00004517          	auipc	a0,0x4
    80003580:	f3c50513          	addi	a0,a0,-196 # 800074b8 <etext+0x4b8>
    80003584:	a5cfd0ef          	jal	800007e0 <panic>

0000000080003588 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003588:	1141                	addi	sp,sp,-16
    8000358a:	e422                	sd	s0,8(sp)
    8000358c:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    8000358e:	411c                	lw	a5,0(a0)
    80003590:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003592:	415c                	lw	a5,4(a0)
    80003594:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003596:	04451783          	lh	a5,68(a0)
    8000359a:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    8000359e:	04a51783          	lh	a5,74(a0)
    800035a2:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    800035a6:	04c56783          	lwu	a5,76(a0)
    800035aa:	e99c                	sd	a5,16(a1)
}
    800035ac:	6422                	ld	s0,8(sp)
    800035ae:	0141                	addi	sp,sp,16
    800035b0:	8082                	ret

00000000800035b2 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    800035b2:	457c                	lw	a5,76(a0)
    800035b4:	0ed7eb63          	bltu	a5,a3,800036aa <readi+0xf8>
{
    800035b8:	7159                	addi	sp,sp,-112
    800035ba:	f486                	sd	ra,104(sp)
    800035bc:	f0a2                	sd	s0,96(sp)
    800035be:	eca6                	sd	s1,88(sp)
    800035c0:	e0d2                	sd	s4,64(sp)
    800035c2:	fc56                	sd	s5,56(sp)
    800035c4:	f85a                	sd	s6,48(sp)
    800035c6:	f45e                	sd	s7,40(sp)
    800035c8:	1880                	addi	s0,sp,112
    800035ca:	8b2a                	mv	s6,a0
    800035cc:	8bae                	mv	s7,a1
    800035ce:	8a32                	mv	s4,a2
    800035d0:	84b6                	mv	s1,a3
    800035d2:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    800035d4:	9f35                	addw	a4,a4,a3
    return 0;
    800035d6:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    800035d8:	0cd76063          	bltu	a4,a3,80003698 <readi+0xe6>
    800035dc:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    800035de:	00e7f463          	bgeu	a5,a4,800035e6 <readi+0x34>
    n = ip->size - off;
    800035e2:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800035e6:	080a8f63          	beqz	s5,80003684 <readi+0xd2>
    800035ea:	e8ca                	sd	s2,80(sp)
    800035ec:	f062                	sd	s8,32(sp)
    800035ee:	ec66                	sd	s9,24(sp)
    800035f0:	e86a                	sd	s10,16(sp)
    800035f2:	e46e                	sd	s11,8(sp)
    800035f4:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800035f6:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    800035fa:	5c7d                	li	s8,-1
    800035fc:	a80d                	j	8000362e <readi+0x7c>
    800035fe:	020d1d93          	slli	s11,s10,0x20
    80003602:	020ddd93          	srli	s11,s11,0x20
    80003606:	05890613          	addi	a2,s2,88
    8000360a:	86ee                	mv	a3,s11
    8000360c:	963a                	add	a2,a2,a4
    8000360e:	85d2                	mv	a1,s4
    80003610:	855e                	mv	a0,s7
    80003612:	c35fe0ef          	jal	80002246 <either_copyout>
    80003616:	05850763          	beq	a0,s8,80003664 <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    8000361a:	854a                	mv	a0,s2
    8000361c:	e42ff0ef          	jal	80002c5e <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003620:	013d09bb          	addw	s3,s10,s3
    80003624:	009d04bb          	addw	s1,s10,s1
    80003628:	9a6e                	add	s4,s4,s11
    8000362a:	0559f763          	bgeu	s3,s5,80003678 <readi+0xc6>
    uint addr = bmap(ip, off/BSIZE);
    8000362e:	00a4d59b          	srliw	a1,s1,0xa
    80003632:	855a                	mv	a0,s6
    80003634:	8a7ff0ef          	jal	80002eda <bmap>
    80003638:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    8000363c:	c5b1                	beqz	a1,80003688 <readi+0xd6>
    bp = bread(ip->dev, addr);
    8000363e:	000b2503          	lw	a0,0(s6)
    80003642:	d14ff0ef          	jal	80002b56 <bread>
    80003646:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003648:	3ff4f713          	andi	a4,s1,1023
    8000364c:	40ec87bb          	subw	a5,s9,a4
    80003650:	413a86bb          	subw	a3,s5,s3
    80003654:	8d3e                	mv	s10,a5
    80003656:	2781                	sext.w	a5,a5
    80003658:	0006861b          	sext.w	a2,a3
    8000365c:	faf671e3          	bgeu	a2,a5,800035fe <readi+0x4c>
    80003660:	8d36                	mv	s10,a3
    80003662:	bf71                	j	800035fe <readi+0x4c>
      brelse(bp);
    80003664:	854a                	mv	a0,s2
    80003666:	df8ff0ef          	jal	80002c5e <brelse>
      tot = -1;
    8000366a:	59fd                	li	s3,-1
      break;
    8000366c:	6946                	ld	s2,80(sp)
    8000366e:	7c02                	ld	s8,32(sp)
    80003670:	6ce2                	ld	s9,24(sp)
    80003672:	6d42                	ld	s10,16(sp)
    80003674:	6da2                	ld	s11,8(sp)
    80003676:	a831                	j	80003692 <readi+0xe0>
    80003678:	6946                	ld	s2,80(sp)
    8000367a:	7c02                	ld	s8,32(sp)
    8000367c:	6ce2                	ld	s9,24(sp)
    8000367e:	6d42                	ld	s10,16(sp)
    80003680:	6da2                	ld	s11,8(sp)
    80003682:	a801                	j	80003692 <readi+0xe0>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003684:	89d6                	mv	s3,s5
    80003686:	a031                	j	80003692 <readi+0xe0>
    80003688:	6946                	ld	s2,80(sp)
    8000368a:	7c02                	ld	s8,32(sp)
    8000368c:	6ce2                	ld	s9,24(sp)
    8000368e:	6d42                	ld	s10,16(sp)
    80003690:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003692:	0009851b          	sext.w	a0,s3
    80003696:	69a6                	ld	s3,72(sp)
}
    80003698:	70a6                	ld	ra,104(sp)
    8000369a:	7406                	ld	s0,96(sp)
    8000369c:	64e6                	ld	s1,88(sp)
    8000369e:	6a06                	ld	s4,64(sp)
    800036a0:	7ae2                	ld	s5,56(sp)
    800036a2:	7b42                	ld	s6,48(sp)
    800036a4:	7ba2                	ld	s7,40(sp)
    800036a6:	6165                	addi	sp,sp,112
    800036a8:	8082                	ret
    return 0;
    800036aa:	4501                	li	a0,0
}
    800036ac:	8082                	ret

00000000800036ae <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    800036ae:	457c                	lw	a5,76(a0)
    800036b0:	10d7e063          	bltu	a5,a3,800037b0 <writei+0x102>
{
    800036b4:	7159                	addi	sp,sp,-112
    800036b6:	f486                	sd	ra,104(sp)
    800036b8:	f0a2                	sd	s0,96(sp)
    800036ba:	e8ca                	sd	s2,80(sp)
    800036bc:	e0d2                	sd	s4,64(sp)
    800036be:	fc56                	sd	s5,56(sp)
    800036c0:	f85a                	sd	s6,48(sp)
    800036c2:	f45e                	sd	s7,40(sp)
    800036c4:	1880                	addi	s0,sp,112
    800036c6:	8aaa                	mv	s5,a0
    800036c8:	8bae                	mv	s7,a1
    800036ca:	8a32                	mv	s4,a2
    800036cc:	8936                	mv	s2,a3
    800036ce:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    800036d0:	00e687bb          	addw	a5,a3,a4
    800036d4:	0ed7e063          	bltu	a5,a3,800037b4 <writei+0x106>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    800036d8:	00043737          	lui	a4,0x43
    800036dc:	0cf76e63          	bltu	a4,a5,800037b8 <writei+0x10a>
    800036e0:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800036e2:	0a0b0f63          	beqz	s6,800037a0 <writei+0xf2>
    800036e6:	eca6                	sd	s1,88(sp)
    800036e8:	f062                	sd	s8,32(sp)
    800036ea:	ec66                	sd	s9,24(sp)
    800036ec:	e86a                	sd	s10,16(sp)
    800036ee:	e46e                	sd	s11,8(sp)
    800036f0:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800036f2:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    800036f6:	5c7d                	li	s8,-1
    800036f8:	a825                	j	80003730 <writei+0x82>
    800036fa:	020d1d93          	slli	s11,s10,0x20
    800036fe:	020ddd93          	srli	s11,s11,0x20
    80003702:	05848513          	addi	a0,s1,88
    80003706:	86ee                	mv	a3,s11
    80003708:	8652                	mv	a2,s4
    8000370a:	85de                	mv	a1,s7
    8000370c:	953a                	add	a0,a0,a4
    8000370e:	b83fe0ef          	jal	80002290 <either_copyin>
    80003712:	05850a63          	beq	a0,s8,80003766 <writei+0xb8>
      brelse(bp);
      break;
    }
    log_write(bp);
    80003716:	8526                	mv	a0,s1
    80003718:	678000ef          	jal	80003d90 <log_write>
    brelse(bp);
    8000371c:	8526                	mv	a0,s1
    8000371e:	d40ff0ef          	jal	80002c5e <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003722:	013d09bb          	addw	s3,s10,s3
    80003726:	012d093b          	addw	s2,s10,s2
    8000372a:	9a6e                	add	s4,s4,s11
    8000372c:	0569f063          	bgeu	s3,s6,8000376c <writei+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    80003730:	00a9559b          	srliw	a1,s2,0xa
    80003734:	8556                	mv	a0,s5
    80003736:	fa4ff0ef          	jal	80002eda <bmap>
    8000373a:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    8000373e:	c59d                	beqz	a1,8000376c <writei+0xbe>
    bp = bread(ip->dev, addr);
    80003740:	000aa503          	lw	a0,0(s5)
    80003744:	c12ff0ef          	jal	80002b56 <bread>
    80003748:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    8000374a:	3ff97713          	andi	a4,s2,1023
    8000374e:	40ec87bb          	subw	a5,s9,a4
    80003752:	413b06bb          	subw	a3,s6,s3
    80003756:	8d3e                	mv	s10,a5
    80003758:	2781                	sext.w	a5,a5
    8000375a:	0006861b          	sext.w	a2,a3
    8000375e:	f8f67ee3          	bgeu	a2,a5,800036fa <writei+0x4c>
    80003762:	8d36                	mv	s10,a3
    80003764:	bf59                	j	800036fa <writei+0x4c>
      brelse(bp);
    80003766:	8526                	mv	a0,s1
    80003768:	cf6ff0ef          	jal	80002c5e <brelse>
  }

  if(off > ip->size)
    8000376c:	04caa783          	lw	a5,76(s5)
    80003770:	0327fa63          	bgeu	a5,s2,800037a4 <writei+0xf6>
    ip->size = off;
    80003774:	052aa623          	sw	s2,76(s5)
    80003778:	64e6                	ld	s1,88(sp)
    8000377a:	7c02                	ld	s8,32(sp)
    8000377c:	6ce2                	ld	s9,24(sp)
    8000377e:	6d42                	ld	s10,16(sp)
    80003780:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003782:	8556                	mv	a0,s5
    80003784:	9ebff0ef          	jal	8000316e <iupdate>

  return tot;
    80003788:	0009851b          	sext.w	a0,s3
    8000378c:	69a6                	ld	s3,72(sp)
}
    8000378e:	70a6                	ld	ra,104(sp)
    80003790:	7406                	ld	s0,96(sp)
    80003792:	6946                	ld	s2,80(sp)
    80003794:	6a06                	ld	s4,64(sp)
    80003796:	7ae2                	ld	s5,56(sp)
    80003798:	7b42                	ld	s6,48(sp)
    8000379a:	7ba2                	ld	s7,40(sp)
    8000379c:	6165                	addi	sp,sp,112
    8000379e:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800037a0:	89da                	mv	s3,s6
    800037a2:	b7c5                	j	80003782 <writei+0xd4>
    800037a4:	64e6                	ld	s1,88(sp)
    800037a6:	7c02                	ld	s8,32(sp)
    800037a8:	6ce2                	ld	s9,24(sp)
    800037aa:	6d42                	ld	s10,16(sp)
    800037ac:	6da2                	ld	s11,8(sp)
    800037ae:	bfd1                	j	80003782 <writei+0xd4>
    return -1;
    800037b0:	557d                	li	a0,-1
}
    800037b2:	8082                	ret
    return -1;
    800037b4:	557d                	li	a0,-1
    800037b6:	bfe1                	j	8000378e <writei+0xe0>
    return -1;
    800037b8:	557d                	li	a0,-1
    800037ba:	bfd1                	j	8000378e <writei+0xe0>

00000000800037bc <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    800037bc:	1141                	addi	sp,sp,-16
    800037be:	e406                	sd	ra,8(sp)
    800037c0:	e022                	sd	s0,0(sp)
    800037c2:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    800037c4:	4639                	li	a2,14
    800037c6:	da8fd0ef          	jal	80000d6e <strncmp>
}
    800037ca:	60a2                	ld	ra,8(sp)
    800037cc:	6402                	ld	s0,0(sp)
    800037ce:	0141                	addi	sp,sp,16
    800037d0:	8082                	ret

00000000800037d2 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    800037d2:	7139                	addi	sp,sp,-64
    800037d4:	fc06                	sd	ra,56(sp)
    800037d6:	f822                	sd	s0,48(sp)
    800037d8:	f426                	sd	s1,40(sp)
    800037da:	f04a                	sd	s2,32(sp)
    800037dc:	ec4e                	sd	s3,24(sp)
    800037de:	e852                	sd	s4,16(sp)
    800037e0:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    800037e2:	04451703          	lh	a4,68(a0)
    800037e6:	4785                	li	a5,1
    800037e8:	00f71a63          	bne	a4,a5,800037fc <dirlookup+0x2a>
    800037ec:	892a                	mv	s2,a0
    800037ee:	89ae                	mv	s3,a1
    800037f0:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    800037f2:	457c                	lw	a5,76(a0)
    800037f4:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    800037f6:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    800037f8:	e39d                	bnez	a5,8000381e <dirlookup+0x4c>
    800037fa:	a095                	j	8000385e <dirlookup+0x8c>
    panic("dirlookup not DIR");
    800037fc:	00004517          	auipc	a0,0x4
    80003800:	cd450513          	addi	a0,a0,-812 # 800074d0 <etext+0x4d0>
    80003804:	fddfc0ef          	jal	800007e0 <panic>
      panic("dirlookup read");
    80003808:	00004517          	auipc	a0,0x4
    8000380c:	ce050513          	addi	a0,a0,-800 # 800074e8 <etext+0x4e8>
    80003810:	fd1fc0ef          	jal	800007e0 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003814:	24c1                	addiw	s1,s1,16
    80003816:	04c92783          	lw	a5,76(s2)
    8000381a:	04f4f163          	bgeu	s1,a5,8000385c <dirlookup+0x8a>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000381e:	4741                	li	a4,16
    80003820:	86a6                	mv	a3,s1
    80003822:	fc040613          	addi	a2,s0,-64
    80003826:	4581                	li	a1,0
    80003828:	854a                	mv	a0,s2
    8000382a:	d89ff0ef          	jal	800035b2 <readi>
    8000382e:	47c1                	li	a5,16
    80003830:	fcf51ce3          	bne	a0,a5,80003808 <dirlookup+0x36>
    if(de.inum == 0)
    80003834:	fc045783          	lhu	a5,-64(s0)
    80003838:	dff1                	beqz	a5,80003814 <dirlookup+0x42>
    if(namecmp(name, de.name) == 0){
    8000383a:	fc240593          	addi	a1,s0,-62
    8000383e:	854e                	mv	a0,s3
    80003840:	f7dff0ef          	jal	800037bc <namecmp>
    80003844:	f961                	bnez	a0,80003814 <dirlookup+0x42>
      if(poff)
    80003846:	000a0463          	beqz	s4,8000384e <dirlookup+0x7c>
        *poff = off;
    8000384a:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    8000384e:	fc045583          	lhu	a1,-64(s0)
    80003852:	00092503          	lw	a0,0(s2)
    80003856:	f58ff0ef          	jal	80002fae <iget>
    8000385a:	a011                	j	8000385e <dirlookup+0x8c>
  return 0;
    8000385c:	4501                	li	a0,0
}
    8000385e:	70e2                	ld	ra,56(sp)
    80003860:	7442                	ld	s0,48(sp)
    80003862:	74a2                	ld	s1,40(sp)
    80003864:	7902                	ld	s2,32(sp)
    80003866:	69e2                	ld	s3,24(sp)
    80003868:	6a42                	ld	s4,16(sp)
    8000386a:	6121                	addi	sp,sp,64
    8000386c:	8082                	ret

000000008000386e <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    8000386e:	711d                	addi	sp,sp,-96
    80003870:	ec86                	sd	ra,88(sp)
    80003872:	e8a2                	sd	s0,80(sp)
    80003874:	e4a6                	sd	s1,72(sp)
    80003876:	e0ca                	sd	s2,64(sp)
    80003878:	fc4e                	sd	s3,56(sp)
    8000387a:	f852                	sd	s4,48(sp)
    8000387c:	f456                	sd	s5,40(sp)
    8000387e:	f05a                	sd	s6,32(sp)
    80003880:	ec5e                	sd	s7,24(sp)
    80003882:	e862                	sd	s8,16(sp)
    80003884:	e466                	sd	s9,8(sp)
    80003886:	1080                	addi	s0,sp,96
    80003888:	84aa                	mv	s1,a0
    8000388a:	8b2e                	mv	s6,a1
    8000388c:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    8000388e:	00054703          	lbu	a4,0(a0)
    80003892:	02f00793          	li	a5,47
    80003896:	00f70e63          	beq	a4,a5,800038b2 <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    8000389a:	834fe0ef          	jal	800018ce <myproc>
    8000389e:	15053503          	ld	a0,336(a0)
    800038a2:	94bff0ef          	jal	800031ec <idup>
    800038a6:	8a2a                	mv	s4,a0
  while(*path == '/')
    800038a8:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    800038ac:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    800038ae:	4b85                	li	s7,1
    800038b0:	a871                	j	8000394c <namex+0xde>
    ip = iget(ROOTDEV, ROOTINO);
    800038b2:	4585                	li	a1,1
    800038b4:	4505                	li	a0,1
    800038b6:	ef8ff0ef          	jal	80002fae <iget>
    800038ba:	8a2a                	mv	s4,a0
    800038bc:	b7f5                	j	800038a8 <namex+0x3a>
      iunlockput(ip);
    800038be:	8552                	mv	a0,s4
    800038c0:	b6dff0ef          	jal	8000342c <iunlockput>
      return 0;
    800038c4:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    800038c6:	8552                	mv	a0,s4
    800038c8:	60e6                	ld	ra,88(sp)
    800038ca:	6446                	ld	s0,80(sp)
    800038cc:	64a6                	ld	s1,72(sp)
    800038ce:	6906                	ld	s2,64(sp)
    800038d0:	79e2                	ld	s3,56(sp)
    800038d2:	7a42                	ld	s4,48(sp)
    800038d4:	7aa2                	ld	s5,40(sp)
    800038d6:	7b02                	ld	s6,32(sp)
    800038d8:	6be2                	ld	s7,24(sp)
    800038da:	6c42                	ld	s8,16(sp)
    800038dc:	6ca2                	ld	s9,8(sp)
    800038de:	6125                	addi	sp,sp,96
    800038e0:	8082                	ret
      iunlock(ip);
    800038e2:	8552                	mv	a0,s4
    800038e4:	9edff0ef          	jal	800032d0 <iunlock>
      return ip;
    800038e8:	bff9                	j	800038c6 <namex+0x58>
      iunlockput(ip);
    800038ea:	8552                	mv	a0,s4
    800038ec:	b41ff0ef          	jal	8000342c <iunlockput>
      return 0;
    800038f0:	8a4e                	mv	s4,s3
    800038f2:	bfd1                	j	800038c6 <namex+0x58>
  len = path - s;
    800038f4:	40998633          	sub	a2,s3,s1
    800038f8:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    800038fc:	099c5063          	bge	s8,s9,8000397c <namex+0x10e>
    memmove(name, s, DIRSIZ);
    80003900:	4639                	li	a2,14
    80003902:	85a6                	mv	a1,s1
    80003904:	8556                	mv	a0,s5
    80003906:	bf8fd0ef          	jal	80000cfe <memmove>
    8000390a:	84ce                	mv	s1,s3
  while(*path == '/')
    8000390c:	0004c783          	lbu	a5,0(s1)
    80003910:	01279763          	bne	a5,s2,8000391e <namex+0xb0>
    path++;
    80003914:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003916:	0004c783          	lbu	a5,0(s1)
    8000391a:	ff278de3          	beq	a5,s2,80003914 <namex+0xa6>
    ilock(ip);
    8000391e:	8552                	mv	a0,s4
    80003920:	903ff0ef          	jal	80003222 <ilock>
    if(ip->type != T_DIR){
    80003924:	044a1783          	lh	a5,68(s4)
    80003928:	f9779be3          	bne	a5,s7,800038be <namex+0x50>
    if(nameiparent && *path == '\0'){
    8000392c:	000b0563          	beqz	s6,80003936 <namex+0xc8>
    80003930:	0004c783          	lbu	a5,0(s1)
    80003934:	d7dd                	beqz	a5,800038e2 <namex+0x74>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003936:	4601                	li	a2,0
    80003938:	85d6                	mv	a1,s5
    8000393a:	8552                	mv	a0,s4
    8000393c:	e97ff0ef          	jal	800037d2 <dirlookup>
    80003940:	89aa                	mv	s3,a0
    80003942:	d545                	beqz	a0,800038ea <namex+0x7c>
    iunlockput(ip);
    80003944:	8552                	mv	a0,s4
    80003946:	ae7ff0ef          	jal	8000342c <iunlockput>
    ip = next;
    8000394a:	8a4e                	mv	s4,s3
  while(*path == '/')
    8000394c:	0004c783          	lbu	a5,0(s1)
    80003950:	01279763          	bne	a5,s2,8000395e <namex+0xf0>
    path++;
    80003954:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003956:	0004c783          	lbu	a5,0(s1)
    8000395a:	ff278de3          	beq	a5,s2,80003954 <namex+0xe6>
  if(*path == 0)
    8000395e:	cb8d                	beqz	a5,80003990 <namex+0x122>
  while(*path != '/' && *path != 0)
    80003960:	0004c783          	lbu	a5,0(s1)
    80003964:	89a6                	mv	s3,s1
  len = path - s;
    80003966:	4c81                	li	s9,0
    80003968:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    8000396a:	01278963          	beq	a5,s2,8000397c <namex+0x10e>
    8000396e:	d3d9                	beqz	a5,800038f4 <namex+0x86>
    path++;
    80003970:	0985                	addi	s3,s3,1
  while(*path != '/' && *path != 0)
    80003972:	0009c783          	lbu	a5,0(s3)
    80003976:	ff279ce3          	bne	a5,s2,8000396e <namex+0x100>
    8000397a:	bfad                	j	800038f4 <namex+0x86>
    memmove(name, s, len);
    8000397c:	2601                	sext.w	a2,a2
    8000397e:	85a6                	mv	a1,s1
    80003980:	8556                	mv	a0,s5
    80003982:	b7cfd0ef          	jal	80000cfe <memmove>
    name[len] = 0;
    80003986:	9cd6                	add	s9,s9,s5
    80003988:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    8000398c:	84ce                	mv	s1,s3
    8000398e:	bfbd                	j	8000390c <namex+0x9e>
  if(nameiparent){
    80003990:	f20b0be3          	beqz	s6,800038c6 <namex+0x58>
    iput(ip);
    80003994:	8552                	mv	a0,s4
    80003996:	a0fff0ef          	jal	800033a4 <iput>
    return 0;
    8000399a:	4a01                	li	s4,0
    8000399c:	b72d                	j	800038c6 <namex+0x58>

000000008000399e <dirlink>:
{
    8000399e:	7139                	addi	sp,sp,-64
    800039a0:	fc06                	sd	ra,56(sp)
    800039a2:	f822                	sd	s0,48(sp)
    800039a4:	f04a                	sd	s2,32(sp)
    800039a6:	ec4e                	sd	s3,24(sp)
    800039a8:	e852                	sd	s4,16(sp)
    800039aa:	0080                	addi	s0,sp,64
    800039ac:	892a                	mv	s2,a0
    800039ae:	8a2e                	mv	s4,a1
    800039b0:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    800039b2:	4601                	li	a2,0
    800039b4:	e1fff0ef          	jal	800037d2 <dirlookup>
    800039b8:	e535                	bnez	a0,80003a24 <dirlink+0x86>
    800039ba:	f426                	sd	s1,40(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    800039bc:	04c92483          	lw	s1,76(s2)
    800039c0:	c48d                	beqz	s1,800039ea <dirlink+0x4c>
    800039c2:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800039c4:	4741                	li	a4,16
    800039c6:	86a6                	mv	a3,s1
    800039c8:	fc040613          	addi	a2,s0,-64
    800039cc:	4581                	li	a1,0
    800039ce:	854a                	mv	a0,s2
    800039d0:	be3ff0ef          	jal	800035b2 <readi>
    800039d4:	47c1                	li	a5,16
    800039d6:	04f51b63          	bne	a0,a5,80003a2c <dirlink+0x8e>
    if(de.inum == 0)
    800039da:	fc045783          	lhu	a5,-64(s0)
    800039de:	c791                	beqz	a5,800039ea <dirlink+0x4c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    800039e0:	24c1                	addiw	s1,s1,16
    800039e2:	04c92783          	lw	a5,76(s2)
    800039e6:	fcf4efe3          	bltu	s1,a5,800039c4 <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    800039ea:	4639                	li	a2,14
    800039ec:	85d2                	mv	a1,s4
    800039ee:	fc240513          	addi	a0,s0,-62
    800039f2:	bb2fd0ef          	jal	80000da4 <strncpy>
  de.inum = inum;
    800039f6:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800039fa:	4741                	li	a4,16
    800039fc:	86a6                	mv	a3,s1
    800039fe:	fc040613          	addi	a2,s0,-64
    80003a02:	4581                	li	a1,0
    80003a04:	854a                	mv	a0,s2
    80003a06:	ca9ff0ef          	jal	800036ae <writei>
    80003a0a:	1541                	addi	a0,a0,-16
    80003a0c:	00a03533          	snez	a0,a0
    80003a10:	40a00533          	neg	a0,a0
    80003a14:	74a2                	ld	s1,40(sp)
}
    80003a16:	70e2                	ld	ra,56(sp)
    80003a18:	7442                	ld	s0,48(sp)
    80003a1a:	7902                	ld	s2,32(sp)
    80003a1c:	69e2                	ld	s3,24(sp)
    80003a1e:	6a42                	ld	s4,16(sp)
    80003a20:	6121                	addi	sp,sp,64
    80003a22:	8082                	ret
    iput(ip);
    80003a24:	981ff0ef          	jal	800033a4 <iput>
    return -1;
    80003a28:	557d                	li	a0,-1
    80003a2a:	b7f5                	j	80003a16 <dirlink+0x78>
      panic("dirlink read");
    80003a2c:	00004517          	auipc	a0,0x4
    80003a30:	acc50513          	addi	a0,a0,-1332 # 800074f8 <etext+0x4f8>
    80003a34:	dadfc0ef          	jal	800007e0 <panic>

0000000080003a38 <namei>:

struct inode*
namei(char *path)
{
    80003a38:	1101                	addi	sp,sp,-32
    80003a3a:	ec06                	sd	ra,24(sp)
    80003a3c:	e822                	sd	s0,16(sp)
    80003a3e:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003a40:	fe040613          	addi	a2,s0,-32
    80003a44:	4581                	li	a1,0
    80003a46:	e29ff0ef          	jal	8000386e <namex>
}
    80003a4a:	60e2                	ld	ra,24(sp)
    80003a4c:	6442                	ld	s0,16(sp)
    80003a4e:	6105                	addi	sp,sp,32
    80003a50:	8082                	ret

0000000080003a52 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003a52:	1141                	addi	sp,sp,-16
    80003a54:	e406                	sd	ra,8(sp)
    80003a56:	e022                	sd	s0,0(sp)
    80003a58:	0800                	addi	s0,sp,16
    80003a5a:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003a5c:	4585                	li	a1,1
    80003a5e:	e11ff0ef          	jal	8000386e <namex>
}
    80003a62:	60a2                	ld	ra,8(sp)
    80003a64:	6402                	ld	s0,0(sp)
    80003a66:	0141                	addi	sp,sp,16
    80003a68:	8082                	ret

0000000080003a6a <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003a6a:	1101                	addi	sp,sp,-32
    80003a6c:	ec06                	sd	ra,24(sp)
    80003a6e:	e822                	sd	s0,16(sp)
    80003a70:	e426                	sd	s1,8(sp)
    80003a72:	e04a                	sd	s2,0(sp)
    80003a74:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003a76:	0001f917          	auipc	s2,0x1f
    80003a7a:	a6290913          	addi	s2,s2,-1438 # 800224d8 <log>
    80003a7e:	01892583          	lw	a1,24(s2)
    80003a82:	02492503          	lw	a0,36(s2)
    80003a86:	8d0ff0ef          	jal	80002b56 <bread>
    80003a8a:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003a8c:	02892603          	lw	a2,40(s2)
    80003a90:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003a92:	00c05f63          	blez	a2,80003ab0 <write_head+0x46>
    80003a96:	0001f717          	auipc	a4,0x1f
    80003a9a:	a6e70713          	addi	a4,a4,-1426 # 80022504 <log+0x2c>
    80003a9e:	87aa                	mv	a5,a0
    80003aa0:	060a                	slli	a2,a2,0x2
    80003aa2:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003aa4:	4314                	lw	a3,0(a4)
    80003aa6:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003aa8:	0711                	addi	a4,a4,4
    80003aaa:	0791                	addi	a5,a5,4
    80003aac:	fec79ce3          	bne	a5,a2,80003aa4 <write_head+0x3a>
  }
  bwrite(buf);
    80003ab0:	8526                	mv	a0,s1
    80003ab2:	97aff0ef          	jal	80002c2c <bwrite>
  brelse(buf);
    80003ab6:	8526                	mv	a0,s1
    80003ab8:	9a6ff0ef          	jal	80002c5e <brelse>
}
    80003abc:	60e2                	ld	ra,24(sp)
    80003abe:	6442                	ld	s0,16(sp)
    80003ac0:	64a2                	ld	s1,8(sp)
    80003ac2:	6902                	ld	s2,0(sp)
    80003ac4:	6105                	addi	sp,sp,32
    80003ac6:	8082                	ret

0000000080003ac8 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003ac8:	0001f797          	auipc	a5,0x1f
    80003acc:	a387a783          	lw	a5,-1480(a5) # 80022500 <log+0x28>
    80003ad0:	0af05e63          	blez	a5,80003b8c <install_trans+0xc4>
{
    80003ad4:	715d                	addi	sp,sp,-80
    80003ad6:	e486                	sd	ra,72(sp)
    80003ad8:	e0a2                	sd	s0,64(sp)
    80003ada:	fc26                	sd	s1,56(sp)
    80003adc:	f84a                	sd	s2,48(sp)
    80003ade:	f44e                	sd	s3,40(sp)
    80003ae0:	f052                	sd	s4,32(sp)
    80003ae2:	ec56                	sd	s5,24(sp)
    80003ae4:	e85a                	sd	s6,16(sp)
    80003ae6:	e45e                	sd	s7,8(sp)
    80003ae8:	0880                	addi	s0,sp,80
    80003aea:	8b2a                	mv	s6,a0
    80003aec:	0001fa97          	auipc	s5,0x1f
    80003af0:	a18a8a93          	addi	s5,s5,-1512 # 80022504 <log+0x2c>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003af4:	4981                	li	s3,0
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003af6:	00004b97          	auipc	s7,0x4
    80003afa:	a12b8b93          	addi	s7,s7,-1518 # 80007508 <etext+0x508>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003afe:	0001fa17          	auipc	s4,0x1f
    80003b02:	9daa0a13          	addi	s4,s4,-1574 # 800224d8 <log>
    80003b06:	a025                	j	80003b2e <install_trans+0x66>
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003b08:	000aa603          	lw	a2,0(s5)
    80003b0c:	85ce                	mv	a1,s3
    80003b0e:	855e                	mv	a0,s7
    80003b10:	9ebfc0ef          	jal	800004fa <printf>
    80003b14:	a839                	j	80003b32 <install_trans+0x6a>
    brelse(lbuf);
    80003b16:	854a                	mv	a0,s2
    80003b18:	946ff0ef          	jal	80002c5e <brelse>
    brelse(dbuf);
    80003b1c:	8526                	mv	a0,s1
    80003b1e:	940ff0ef          	jal	80002c5e <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003b22:	2985                	addiw	s3,s3,1
    80003b24:	0a91                	addi	s5,s5,4
    80003b26:	028a2783          	lw	a5,40(s4)
    80003b2a:	04f9d663          	bge	s3,a5,80003b76 <install_trans+0xae>
    if(recovering) {
    80003b2e:	fc0b1de3          	bnez	s6,80003b08 <install_trans+0x40>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003b32:	018a2583          	lw	a1,24(s4)
    80003b36:	013585bb          	addw	a1,a1,s3
    80003b3a:	2585                	addiw	a1,a1,1
    80003b3c:	024a2503          	lw	a0,36(s4)
    80003b40:	816ff0ef          	jal	80002b56 <bread>
    80003b44:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80003b46:	000aa583          	lw	a1,0(s5)
    80003b4a:	024a2503          	lw	a0,36(s4)
    80003b4e:	808ff0ef          	jal	80002b56 <bread>
    80003b52:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003b54:	40000613          	li	a2,1024
    80003b58:	05890593          	addi	a1,s2,88
    80003b5c:	05850513          	addi	a0,a0,88
    80003b60:	99efd0ef          	jal	80000cfe <memmove>
    bwrite(dbuf);  // write dst to disk
    80003b64:	8526                	mv	a0,s1
    80003b66:	8c6ff0ef          	jal	80002c2c <bwrite>
    if(recovering == 0)
    80003b6a:	fa0b16e3          	bnez	s6,80003b16 <install_trans+0x4e>
      bunpin(dbuf);
    80003b6e:	8526                	mv	a0,s1
    80003b70:	9aaff0ef          	jal	80002d1a <bunpin>
    80003b74:	b74d                	j	80003b16 <install_trans+0x4e>
}
    80003b76:	60a6                	ld	ra,72(sp)
    80003b78:	6406                	ld	s0,64(sp)
    80003b7a:	74e2                	ld	s1,56(sp)
    80003b7c:	7942                	ld	s2,48(sp)
    80003b7e:	79a2                	ld	s3,40(sp)
    80003b80:	7a02                	ld	s4,32(sp)
    80003b82:	6ae2                	ld	s5,24(sp)
    80003b84:	6b42                	ld	s6,16(sp)
    80003b86:	6ba2                	ld	s7,8(sp)
    80003b88:	6161                	addi	sp,sp,80
    80003b8a:	8082                	ret
    80003b8c:	8082                	ret

0000000080003b8e <initlog>:
{
    80003b8e:	7179                	addi	sp,sp,-48
    80003b90:	f406                	sd	ra,40(sp)
    80003b92:	f022                	sd	s0,32(sp)
    80003b94:	ec26                	sd	s1,24(sp)
    80003b96:	e84a                	sd	s2,16(sp)
    80003b98:	e44e                	sd	s3,8(sp)
    80003b9a:	1800                	addi	s0,sp,48
    80003b9c:	892a                	mv	s2,a0
    80003b9e:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003ba0:	0001f497          	auipc	s1,0x1f
    80003ba4:	93848493          	addi	s1,s1,-1736 # 800224d8 <log>
    80003ba8:	00004597          	auipc	a1,0x4
    80003bac:	98058593          	addi	a1,a1,-1664 # 80007528 <etext+0x528>
    80003bb0:	8526                	mv	a0,s1
    80003bb2:	f9dfc0ef          	jal	80000b4e <initlock>
  log.start = sb->logstart;
    80003bb6:	0149a583          	lw	a1,20(s3)
    80003bba:	cc8c                	sw	a1,24(s1)
  log.dev = dev;
    80003bbc:	0324a223          	sw	s2,36(s1)
  struct buf *buf = bread(log.dev, log.start);
    80003bc0:	854a                	mv	a0,s2
    80003bc2:	f95fe0ef          	jal	80002b56 <bread>
  log.lh.n = lh->n;
    80003bc6:	4d30                	lw	a2,88(a0)
    80003bc8:	d490                	sw	a2,40(s1)
  for (i = 0; i < log.lh.n; i++) {
    80003bca:	00c05f63          	blez	a2,80003be8 <initlog+0x5a>
    80003bce:	87aa                	mv	a5,a0
    80003bd0:	0001f717          	auipc	a4,0x1f
    80003bd4:	93470713          	addi	a4,a4,-1740 # 80022504 <log+0x2c>
    80003bd8:	060a                	slli	a2,a2,0x2
    80003bda:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003bdc:	4ff4                	lw	a3,92(a5)
    80003bde:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003be0:	0791                	addi	a5,a5,4
    80003be2:	0711                	addi	a4,a4,4
    80003be4:	fec79ce3          	bne	a5,a2,80003bdc <initlog+0x4e>
  brelse(buf);
    80003be8:	876ff0ef          	jal	80002c5e <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003bec:	4505                	li	a0,1
    80003bee:	edbff0ef          	jal	80003ac8 <install_trans>
  log.lh.n = 0;
    80003bf2:	0001f797          	auipc	a5,0x1f
    80003bf6:	9007a723          	sw	zero,-1778(a5) # 80022500 <log+0x28>
  write_head(); // clear the log
    80003bfa:	e71ff0ef          	jal	80003a6a <write_head>
}
    80003bfe:	70a2                	ld	ra,40(sp)
    80003c00:	7402                	ld	s0,32(sp)
    80003c02:	64e2                	ld	s1,24(sp)
    80003c04:	6942                	ld	s2,16(sp)
    80003c06:	69a2                	ld	s3,8(sp)
    80003c08:	6145                	addi	sp,sp,48
    80003c0a:	8082                	ret

0000000080003c0c <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003c0c:	1101                	addi	sp,sp,-32
    80003c0e:	ec06                	sd	ra,24(sp)
    80003c10:	e822                	sd	s0,16(sp)
    80003c12:	e426                	sd	s1,8(sp)
    80003c14:	e04a                	sd	s2,0(sp)
    80003c16:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003c18:	0001f517          	auipc	a0,0x1f
    80003c1c:	8c050513          	addi	a0,a0,-1856 # 800224d8 <log>
    80003c20:	faffc0ef          	jal	80000bce <acquire>
  while(1){
    if(log.committing){
    80003c24:	0001f497          	auipc	s1,0x1f
    80003c28:	8b448493          	addi	s1,s1,-1868 # 800224d8 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003c2c:	4979                	li	s2,30
    80003c2e:	a029                	j	80003c38 <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003c30:	85a6                	mv	a1,s1
    80003c32:	8526                	mv	a0,s1
    80003c34:	ab6fe0ef          	jal	80001eea <sleep>
    if(log.committing){
    80003c38:	509c                	lw	a5,32(s1)
    80003c3a:	fbfd                	bnez	a5,80003c30 <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003c3c:	4cd8                	lw	a4,28(s1)
    80003c3e:	2705                	addiw	a4,a4,1
    80003c40:	0027179b          	slliw	a5,a4,0x2
    80003c44:	9fb9                	addw	a5,a5,a4
    80003c46:	0017979b          	slliw	a5,a5,0x1
    80003c4a:	5494                	lw	a3,40(s1)
    80003c4c:	9fb5                	addw	a5,a5,a3
    80003c4e:	00f95763          	bge	s2,a5,80003c5c <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80003c52:	85a6                	mv	a1,s1
    80003c54:	8526                	mv	a0,s1
    80003c56:	a94fe0ef          	jal	80001eea <sleep>
    80003c5a:	bff9                	j	80003c38 <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80003c5c:	0001f517          	auipc	a0,0x1f
    80003c60:	87c50513          	addi	a0,a0,-1924 # 800224d8 <log>
    80003c64:	cd58                	sw	a4,28(a0)
      release(&log.lock);
    80003c66:	800fd0ef          	jal	80000c66 <release>
      break;
    }
  }
}
    80003c6a:	60e2                	ld	ra,24(sp)
    80003c6c:	6442                	ld	s0,16(sp)
    80003c6e:	64a2                	ld	s1,8(sp)
    80003c70:	6902                	ld	s2,0(sp)
    80003c72:	6105                	addi	sp,sp,32
    80003c74:	8082                	ret

0000000080003c76 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003c76:	7139                	addi	sp,sp,-64
    80003c78:	fc06                	sd	ra,56(sp)
    80003c7a:	f822                	sd	s0,48(sp)
    80003c7c:	f426                	sd	s1,40(sp)
    80003c7e:	f04a                	sd	s2,32(sp)
    80003c80:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003c82:	0001f497          	auipc	s1,0x1f
    80003c86:	85648493          	addi	s1,s1,-1962 # 800224d8 <log>
    80003c8a:	8526                	mv	a0,s1
    80003c8c:	f43fc0ef          	jal	80000bce <acquire>
  log.outstanding -= 1;
    80003c90:	4cdc                	lw	a5,28(s1)
    80003c92:	37fd                	addiw	a5,a5,-1
    80003c94:	0007891b          	sext.w	s2,a5
    80003c98:	ccdc                	sw	a5,28(s1)
  if(log.committing)
    80003c9a:	509c                	lw	a5,32(s1)
    80003c9c:	ef9d                	bnez	a5,80003cda <end_op+0x64>
    panic("log.committing");
  if(log.outstanding == 0){
    80003c9e:	04091763          	bnez	s2,80003cec <end_op+0x76>
    do_commit = 1;
    log.committing = 1;
    80003ca2:	0001f497          	auipc	s1,0x1f
    80003ca6:	83648493          	addi	s1,s1,-1994 # 800224d8 <log>
    80003caa:	4785                	li	a5,1
    80003cac:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003cae:	8526                	mv	a0,s1
    80003cb0:	fb7fc0ef          	jal	80000c66 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003cb4:	549c                	lw	a5,40(s1)
    80003cb6:	04f04b63          	bgtz	a5,80003d0c <end_op+0x96>
    acquire(&log.lock);
    80003cba:	0001f497          	auipc	s1,0x1f
    80003cbe:	81e48493          	addi	s1,s1,-2018 # 800224d8 <log>
    80003cc2:	8526                	mv	a0,s1
    80003cc4:	f0bfc0ef          	jal	80000bce <acquire>
    log.committing = 0;
    80003cc8:	0204a023          	sw	zero,32(s1)
    wakeup(&log);
    80003ccc:	8526                	mv	a0,s1
    80003cce:	a68fe0ef          	jal	80001f36 <wakeup>
    release(&log.lock);
    80003cd2:	8526                	mv	a0,s1
    80003cd4:	f93fc0ef          	jal	80000c66 <release>
}
    80003cd8:	a025                	j	80003d00 <end_op+0x8a>
    80003cda:	ec4e                	sd	s3,24(sp)
    80003cdc:	e852                	sd	s4,16(sp)
    80003cde:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80003ce0:	00004517          	auipc	a0,0x4
    80003ce4:	85050513          	addi	a0,a0,-1968 # 80007530 <etext+0x530>
    80003ce8:	af9fc0ef          	jal	800007e0 <panic>
    wakeup(&log);
    80003cec:	0001e497          	auipc	s1,0x1e
    80003cf0:	7ec48493          	addi	s1,s1,2028 # 800224d8 <log>
    80003cf4:	8526                	mv	a0,s1
    80003cf6:	a40fe0ef          	jal	80001f36 <wakeup>
  release(&log.lock);
    80003cfa:	8526                	mv	a0,s1
    80003cfc:	f6bfc0ef          	jal	80000c66 <release>
}
    80003d00:	70e2                	ld	ra,56(sp)
    80003d02:	7442                	ld	s0,48(sp)
    80003d04:	74a2                	ld	s1,40(sp)
    80003d06:	7902                	ld	s2,32(sp)
    80003d08:	6121                	addi	sp,sp,64
    80003d0a:	8082                	ret
    80003d0c:	ec4e                	sd	s3,24(sp)
    80003d0e:	e852                	sd	s4,16(sp)
    80003d10:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003d12:	0001ea97          	auipc	s5,0x1e
    80003d16:	7f2a8a93          	addi	s5,s5,2034 # 80022504 <log+0x2c>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80003d1a:	0001ea17          	auipc	s4,0x1e
    80003d1e:	7bea0a13          	addi	s4,s4,1982 # 800224d8 <log>
    80003d22:	018a2583          	lw	a1,24(s4)
    80003d26:	012585bb          	addw	a1,a1,s2
    80003d2a:	2585                	addiw	a1,a1,1
    80003d2c:	024a2503          	lw	a0,36(s4)
    80003d30:	e27fe0ef          	jal	80002b56 <bread>
    80003d34:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003d36:	000aa583          	lw	a1,0(s5)
    80003d3a:	024a2503          	lw	a0,36(s4)
    80003d3e:	e19fe0ef          	jal	80002b56 <bread>
    80003d42:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003d44:	40000613          	li	a2,1024
    80003d48:	05850593          	addi	a1,a0,88
    80003d4c:	05848513          	addi	a0,s1,88
    80003d50:	faffc0ef          	jal	80000cfe <memmove>
    bwrite(to);  // write the log
    80003d54:	8526                	mv	a0,s1
    80003d56:	ed7fe0ef          	jal	80002c2c <bwrite>
    brelse(from);
    80003d5a:	854e                	mv	a0,s3
    80003d5c:	f03fe0ef          	jal	80002c5e <brelse>
    brelse(to);
    80003d60:	8526                	mv	a0,s1
    80003d62:	efdfe0ef          	jal	80002c5e <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003d66:	2905                	addiw	s2,s2,1
    80003d68:	0a91                	addi	s5,s5,4
    80003d6a:	028a2783          	lw	a5,40(s4)
    80003d6e:	faf94ae3          	blt	s2,a5,80003d22 <end_op+0xac>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    80003d72:	cf9ff0ef          	jal	80003a6a <write_head>
    install_trans(0); // Now install writes to home locations
    80003d76:	4501                	li	a0,0
    80003d78:	d51ff0ef          	jal	80003ac8 <install_trans>
    log.lh.n = 0;
    80003d7c:	0001e797          	auipc	a5,0x1e
    80003d80:	7807a223          	sw	zero,1924(a5) # 80022500 <log+0x28>
    write_head();    // Erase the transaction from the log
    80003d84:	ce7ff0ef          	jal	80003a6a <write_head>
    80003d88:	69e2                	ld	s3,24(sp)
    80003d8a:	6a42                	ld	s4,16(sp)
    80003d8c:	6aa2                	ld	s5,8(sp)
    80003d8e:	b735                	j	80003cba <end_op+0x44>

0000000080003d90 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80003d90:	1101                	addi	sp,sp,-32
    80003d92:	ec06                	sd	ra,24(sp)
    80003d94:	e822                	sd	s0,16(sp)
    80003d96:	e426                	sd	s1,8(sp)
    80003d98:	e04a                	sd	s2,0(sp)
    80003d9a:	1000                	addi	s0,sp,32
    80003d9c:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80003d9e:	0001e917          	auipc	s2,0x1e
    80003da2:	73a90913          	addi	s2,s2,1850 # 800224d8 <log>
    80003da6:	854a                	mv	a0,s2
    80003da8:	e27fc0ef          	jal	80000bce <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80003dac:	02892603          	lw	a2,40(s2)
    80003db0:	47f5                	li	a5,29
    80003db2:	04c7cc63          	blt	a5,a2,80003e0a <log_write+0x7a>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003db6:	0001e797          	auipc	a5,0x1e
    80003dba:	73e7a783          	lw	a5,1854(a5) # 800224f4 <log+0x1c>
    80003dbe:	04f05c63          	blez	a5,80003e16 <log_write+0x86>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80003dc2:	4781                	li	a5,0
    80003dc4:	04c05f63          	blez	a2,80003e22 <log_write+0x92>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003dc8:	44cc                	lw	a1,12(s1)
    80003dca:	0001e717          	auipc	a4,0x1e
    80003dce:	73a70713          	addi	a4,a4,1850 # 80022504 <log+0x2c>
  for (i = 0; i < log.lh.n; i++) {
    80003dd2:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003dd4:	4314                	lw	a3,0(a4)
    80003dd6:	04b68663          	beq	a3,a1,80003e22 <log_write+0x92>
  for (i = 0; i < log.lh.n; i++) {
    80003dda:	2785                	addiw	a5,a5,1
    80003ddc:	0711                	addi	a4,a4,4
    80003dde:	fef61be3          	bne	a2,a5,80003dd4 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80003de2:	0621                	addi	a2,a2,8
    80003de4:	060a                	slli	a2,a2,0x2
    80003de6:	0001e797          	auipc	a5,0x1e
    80003dea:	6f278793          	addi	a5,a5,1778 # 800224d8 <log>
    80003dee:	97b2                	add	a5,a5,a2
    80003df0:	44d8                	lw	a4,12(s1)
    80003df2:	c7d8                	sw	a4,12(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80003df4:	8526                	mv	a0,s1
    80003df6:	ef1fe0ef          	jal	80002ce6 <bpin>
    log.lh.n++;
    80003dfa:	0001e717          	auipc	a4,0x1e
    80003dfe:	6de70713          	addi	a4,a4,1758 # 800224d8 <log>
    80003e02:	571c                	lw	a5,40(a4)
    80003e04:	2785                	addiw	a5,a5,1
    80003e06:	d71c                	sw	a5,40(a4)
    80003e08:	a80d                	j	80003e3a <log_write+0xaa>
    panic("too big a transaction");
    80003e0a:	00003517          	auipc	a0,0x3
    80003e0e:	73650513          	addi	a0,a0,1846 # 80007540 <etext+0x540>
    80003e12:	9cffc0ef          	jal	800007e0 <panic>
    panic("log_write outside of trans");
    80003e16:	00003517          	auipc	a0,0x3
    80003e1a:	74250513          	addi	a0,a0,1858 # 80007558 <etext+0x558>
    80003e1e:	9c3fc0ef          	jal	800007e0 <panic>
  log.lh.block[i] = b->blockno;
    80003e22:	00878693          	addi	a3,a5,8
    80003e26:	068a                	slli	a3,a3,0x2
    80003e28:	0001e717          	auipc	a4,0x1e
    80003e2c:	6b070713          	addi	a4,a4,1712 # 800224d8 <log>
    80003e30:	9736                	add	a4,a4,a3
    80003e32:	44d4                	lw	a3,12(s1)
    80003e34:	c754                	sw	a3,12(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80003e36:	faf60fe3          	beq	a2,a5,80003df4 <log_write+0x64>
  }
  release(&log.lock);
    80003e3a:	0001e517          	auipc	a0,0x1e
    80003e3e:	69e50513          	addi	a0,a0,1694 # 800224d8 <log>
    80003e42:	e25fc0ef          	jal	80000c66 <release>
}
    80003e46:	60e2                	ld	ra,24(sp)
    80003e48:	6442                	ld	s0,16(sp)
    80003e4a:	64a2                	ld	s1,8(sp)
    80003e4c:	6902                	ld	s2,0(sp)
    80003e4e:	6105                	addi	sp,sp,32
    80003e50:	8082                	ret

0000000080003e52 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80003e52:	1101                	addi	sp,sp,-32
    80003e54:	ec06                	sd	ra,24(sp)
    80003e56:	e822                	sd	s0,16(sp)
    80003e58:	e426                	sd	s1,8(sp)
    80003e5a:	e04a                	sd	s2,0(sp)
    80003e5c:	1000                	addi	s0,sp,32
    80003e5e:	84aa                	mv	s1,a0
    80003e60:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80003e62:	00003597          	auipc	a1,0x3
    80003e66:	71658593          	addi	a1,a1,1814 # 80007578 <etext+0x578>
    80003e6a:	0521                	addi	a0,a0,8
    80003e6c:	ce3fc0ef          	jal	80000b4e <initlock>
  lk->name = name;
    80003e70:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80003e74:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003e78:	0204a423          	sw	zero,40(s1)
}
    80003e7c:	60e2                	ld	ra,24(sp)
    80003e7e:	6442                	ld	s0,16(sp)
    80003e80:	64a2                	ld	s1,8(sp)
    80003e82:	6902                	ld	s2,0(sp)
    80003e84:	6105                	addi	sp,sp,32
    80003e86:	8082                	ret

0000000080003e88 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80003e88:	1101                	addi	sp,sp,-32
    80003e8a:	ec06                	sd	ra,24(sp)
    80003e8c:	e822                	sd	s0,16(sp)
    80003e8e:	e426                	sd	s1,8(sp)
    80003e90:	e04a                	sd	s2,0(sp)
    80003e92:	1000                	addi	s0,sp,32
    80003e94:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80003e96:	00850913          	addi	s2,a0,8
    80003e9a:	854a                	mv	a0,s2
    80003e9c:	d33fc0ef          	jal	80000bce <acquire>
  while (lk->locked) {
    80003ea0:	409c                	lw	a5,0(s1)
    80003ea2:	c799                	beqz	a5,80003eb0 <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    80003ea4:	85ca                	mv	a1,s2
    80003ea6:	8526                	mv	a0,s1
    80003ea8:	842fe0ef          	jal	80001eea <sleep>
  while (lk->locked) {
    80003eac:	409c                	lw	a5,0(s1)
    80003eae:	fbfd                	bnez	a5,80003ea4 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80003eb0:	4785                	li	a5,1
    80003eb2:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80003eb4:	a1bfd0ef          	jal	800018ce <myproc>
    80003eb8:	591c                	lw	a5,48(a0)
    80003eba:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80003ebc:	854a                	mv	a0,s2
    80003ebe:	da9fc0ef          	jal	80000c66 <release>
}
    80003ec2:	60e2                	ld	ra,24(sp)
    80003ec4:	6442                	ld	s0,16(sp)
    80003ec6:	64a2                	ld	s1,8(sp)
    80003ec8:	6902                	ld	s2,0(sp)
    80003eca:	6105                	addi	sp,sp,32
    80003ecc:	8082                	ret

0000000080003ece <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80003ece:	1101                	addi	sp,sp,-32
    80003ed0:	ec06                	sd	ra,24(sp)
    80003ed2:	e822                	sd	s0,16(sp)
    80003ed4:	e426                	sd	s1,8(sp)
    80003ed6:	e04a                	sd	s2,0(sp)
    80003ed8:	1000                	addi	s0,sp,32
    80003eda:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80003edc:	00850913          	addi	s2,a0,8
    80003ee0:	854a                	mv	a0,s2
    80003ee2:	cedfc0ef          	jal	80000bce <acquire>
  lk->locked = 0;
    80003ee6:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003eea:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80003eee:	8526                	mv	a0,s1
    80003ef0:	846fe0ef          	jal	80001f36 <wakeup>
  release(&lk->lk);
    80003ef4:	854a                	mv	a0,s2
    80003ef6:	d71fc0ef          	jal	80000c66 <release>
}
    80003efa:	60e2                	ld	ra,24(sp)
    80003efc:	6442                	ld	s0,16(sp)
    80003efe:	64a2                	ld	s1,8(sp)
    80003f00:	6902                	ld	s2,0(sp)
    80003f02:	6105                	addi	sp,sp,32
    80003f04:	8082                	ret

0000000080003f06 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80003f06:	7179                	addi	sp,sp,-48
    80003f08:	f406                	sd	ra,40(sp)
    80003f0a:	f022                	sd	s0,32(sp)
    80003f0c:	ec26                	sd	s1,24(sp)
    80003f0e:	e84a                	sd	s2,16(sp)
    80003f10:	1800                	addi	s0,sp,48
    80003f12:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    80003f14:	00850913          	addi	s2,a0,8
    80003f18:	854a                	mv	a0,s2
    80003f1a:	cb5fc0ef          	jal	80000bce <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80003f1e:	409c                	lw	a5,0(s1)
    80003f20:	ef81                	bnez	a5,80003f38 <holdingsleep+0x32>
    80003f22:	4481                	li	s1,0
  release(&lk->lk);
    80003f24:	854a                	mv	a0,s2
    80003f26:	d41fc0ef          	jal	80000c66 <release>
  return r;
}
    80003f2a:	8526                	mv	a0,s1
    80003f2c:	70a2                	ld	ra,40(sp)
    80003f2e:	7402                	ld	s0,32(sp)
    80003f30:	64e2                	ld	s1,24(sp)
    80003f32:	6942                	ld	s2,16(sp)
    80003f34:	6145                	addi	sp,sp,48
    80003f36:	8082                	ret
    80003f38:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    80003f3a:	0284a983          	lw	s3,40(s1)
    80003f3e:	991fd0ef          	jal	800018ce <myproc>
    80003f42:	5904                	lw	s1,48(a0)
    80003f44:	413484b3          	sub	s1,s1,s3
    80003f48:	0014b493          	seqz	s1,s1
    80003f4c:	69a2                	ld	s3,8(sp)
    80003f4e:	bfd9                	j	80003f24 <holdingsleep+0x1e>

0000000080003f50 <fileinit>:
  uint64 count;
} readcount;

void
fileinit(void)
{
    80003f50:	1101                	addi	sp,sp,-32
    80003f52:	ec06                	sd	ra,24(sp)
    80003f54:	e822                	sd	s0,16(sp)
    80003f56:	e426                	sd	s1,8(sp)
    80003f58:	1000                	addi	s0,sp,32
  initlock(&ftable.lock, "ftable");
    80003f5a:	00003597          	auipc	a1,0x3
    80003f5e:	62e58593          	addi	a1,a1,1582 # 80007588 <etext+0x588>
    80003f62:	0001e517          	auipc	a0,0x1e
    80003f66:	6de50513          	addi	a0,a0,1758 # 80022640 <ftable>
    80003f6a:	be5fc0ef          	jal	80000b4e <initlock>
  initlock(&readcount.lock, "readcount");
    80003f6e:	0001e497          	auipc	s1,0x1e
    80003f72:	61248493          	addi	s1,s1,1554 # 80022580 <readcount>
    80003f76:	00003597          	auipc	a1,0x3
    80003f7a:	61a58593          	addi	a1,a1,1562 # 80007590 <etext+0x590>
    80003f7e:	8526                	mv	a0,s1
    80003f80:	bcffc0ef          	jal	80000b4e <initlock>
  readcount.count = 0;
    80003f84:	0004bc23          	sd	zero,24(s1)
}
    80003f88:	60e2                	ld	ra,24(sp)
    80003f8a:	6442                	ld	s0,16(sp)
    80003f8c:	64a2                	ld	s1,8(sp)
    80003f8e:	6105                	addi	sp,sp,32
    80003f90:	8082                	ret

0000000080003f92 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80003f92:	1101                	addi	sp,sp,-32
    80003f94:	ec06                	sd	ra,24(sp)
    80003f96:	e822                	sd	s0,16(sp)
    80003f98:	e426                	sd	s1,8(sp)
    80003f9a:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80003f9c:	0001e517          	auipc	a0,0x1e
    80003fa0:	6a450513          	addi	a0,a0,1700 # 80022640 <ftable>
    80003fa4:	c2bfc0ef          	jal	80000bce <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80003fa8:	0001e497          	auipc	s1,0x1e
    80003fac:	6b048493          	addi	s1,s1,1712 # 80022658 <ftable+0x18>
    80003fb0:	0001f717          	auipc	a4,0x1f
    80003fb4:	64870713          	addi	a4,a4,1608 # 800235f8 <disk>
    if(f->ref == 0){
    80003fb8:	40dc                	lw	a5,4(s1)
    80003fba:	cf89                	beqz	a5,80003fd4 <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80003fbc:	02848493          	addi	s1,s1,40
    80003fc0:	fee49ce3          	bne	s1,a4,80003fb8 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80003fc4:	0001e517          	auipc	a0,0x1e
    80003fc8:	67c50513          	addi	a0,a0,1660 # 80022640 <ftable>
    80003fcc:	c9bfc0ef          	jal	80000c66 <release>
  return 0;
    80003fd0:	4481                	li	s1,0
    80003fd2:	a809                	j	80003fe4 <filealloc+0x52>
      f->ref = 1;
    80003fd4:	4785                	li	a5,1
    80003fd6:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80003fd8:	0001e517          	auipc	a0,0x1e
    80003fdc:	66850513          	addi	a0,a0,1640 # 80022640 <ftable>
    80003fe0:	c87fc0ef          	jal	80000c66 <release>
}
    80003fe4:	8526                	mv	a0,s1
    80003fe6:	60e2                	ld	ra,24(sp)
    80003fe8:	6442                	ld	s0,16(sp)
    80003fea:	64a2                	ld	s1,8(sp)
    80003fec:	6105                	addi	sp,sp,32
    80003fee:	8082                	ret

0000000080003ff0 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    80003ff0:	1101                	addi	sp,sp,-32
    80003ff2:	ec06                	sd	ra,24(sp)
    80003ff4:	e822                	sd	s0,16(sp)
    80003ff6:	e426                	sd	s1,8(sp)
    80003ff8:	1000                	addi	s0,sp,32
    80003ffa:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80003ffc:	0001e517          	auipc	a0,0x1e
    80004000:	64450513          	addi	a0,a0,1604 # 80022640 <ftable>
    80004004:	bcbfc0ef          	jal	80000bce <acquire>
  if(f->ref < 1)
    80004008:	40dc                	lw	a5,4(s1)
    8000400a:	02f05063          	blez	a5,8000402a <filedup+0x3a>
    panic("filedup");
  f->ref++;
    8000400e:	2785                	addiw	a5,a5,1
    80004010:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80004012:	0001e517          	auipc	a0,0x1e
    80004016:	62e50513          	addi	a0,a0,1582 # 80022640 <ftable>
    8000401a:	c4dfc0ef          	jal	80000c66 <release>
  return f;
}
    8000401e:	8526                	mv	a0,s1
    80004020:	60e2                	ld	ra,24(sp)
    80004022:	6442                	ld	s0,16(sp)
    80004024:	64a2                	ld	s1,8(sp)
    80004026:	6105                	addi	sp,sp,32
    80004028:	8082                	ret
    panic("filedup");
    8000402a:	00003517          	auipc	a0,0x3
    8000402e:	57650513          	addi	a0,a0,1398 # 800075a0 <etext+0x5a0>
    80004032:	faefc0ef          	jal	800007e0 <panic>

0000000080004036 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004036:	7139                	addi	sp,sp,-64
    80004038:	fc06                	sd	ra,56(sp)
    8000403a:	f822                	sd	s0,48(sp)
    8000403c:	f426                	sd	s1,40(sp)
    8000403e:	0080                	addi	s0,sp,64
    80004040:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004042:	0001e517          	auipc	a0,0x1e
    80004046:	5fe50513          	addi	a0,a0,1534 # 80022640 <ftable>
    8000404a:	b85fc0ef          	jal	80000bce <acquire>
  if(f->ref < 1)
    8000404e:	40dc                	lw	a5,4(s1)
    80004050:	04f05a63          	blez	a5,800040a4 <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    80004054:	37fd                	addiw	a5,a5,-1
    80004056:	0007871b          	sext.w	a4,a5
    8000405a:	c0dc                	sw	a5,4(s1)
    8000405c:	04e04e63          	bgtz	a4,800040b8 <fileclose+0x82>
    80004060:	f04a                	sd	s2,32(sp)
    80004062:	ec4e                	sd	s3,24(sp)
    80004064:	e852                	sd	s4,16(sp)
    80004066:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004068:	0004a903          	lw	s2,0(s1)
    8000406c:	0094ca83          	lbu	s5,9(s1)
    80004070:	0104ba03          	ld	s4,16(s1)
    80004074:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80004078:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    8000407c:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004080:	0001e517          	auipc	a0,0x1e
    80004084:	5c050513          	addi	a0,a0,1472 # 80022640 <ftable>
    80004088:	bdffc0ef          	jal	80000c66 <release>

  if(ff.type == FD_PIPE){
    8000408c:	4785                	li	a5,1
    8000408e:	04f90063          	beq	s2,a5,800040ce <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80004092:	3979                	addiw	s2,s2,-2
    80004094:	4785                	li	a5,1
    80004096:	0527f563          	bgeu	a5,s2,800040e0 <fileclose+0xaa>
    8000409a:	7902                	ld	s2,32(sp)
    8000409c:	69e2                	ld	s3,24(sp)
    8000409e:	6a42                	ld	s4,16(sp)
    800040a0:	6aa2                	ld	s5,8(sp)
    800040a2:	a00d                	j	800040c4 <fileclose+0x8e>
    800040a4:	f04a                	sd	s2,32(sp)
    800040a6:	ec4e                	sd	s3,24(sp)
    800040a8:	e852                	sd	s4,16(sp)
    800040aa:	e456                	sd	s5,8(sp)
    panic("fileclose");
    800040ac:	00003517          	auipc	a0,0x3
    800040b0:	4fc50513          	addi	a0,a0,1276 # 800075a8 <etext+0x5a8>
    800040b4:	f2cfc0ef          	jal	800007e0 <panic>
    release(&ftable.lock);
    800040b8:	0001e517          	auipc	a0,0x1e
    800040bc:	58850513          	addi	a0,a0,1416 # 80022640 <ftable>
    800040c0:	ba7fc0ef          	jal	80000c66 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    800040c4:	70e2                	ld	ra,56(sp)
    800040c6:	7442                	ld	s0,48(sp)
    800040c8:	74a2                	ld	s1,40(sp)
    800040ca:	6121                	addi	sp,sp,64
    800040cc:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800040ce:	85d6                	mv	a1,s5
    800040d0:	8552                	mv	a0,s4
    800040d2:	352000ef          	jal	80004424 <pipeclose>
    800040d6:	7902                	ld	s2,32(sp)
    800040d8:	69e2                	ld	s3,24(sp)
    800040da:	6a42                	ld	s4,16(sp)
    800040dc:	6aa2                	ld	s5,8(sp)
    800040de:	b7dd                	j	800040c4 <fileclose+0x8e>
    begin_op();
    800040e0:	b2dff0ef          	jal	80003c0c <begin_op>
    iput(ff.ip);
    800040e4:	854e                	mv	a0,s3
    800040e6:	abeff0ef          	jal	800033a4 <iput>
    end_op();
    800040ea:	b8dff0ef          	jal	80003c76 <end_op>
    800040ee:	7902                	ld	s2,32(sp)
    800040f0:	69e2                	ld	s3,24(sp)
    800040f2:	6a42                	ld	s4,16(sp)
    800040f4:	6aa2                	ld	s5,8(sp)
    800040f6:	b7f9                	j	800040c4 <fileclose+0x8e>

00000000800040f8 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800040f8:	715d                	addi	sp,sp,-80
    800040fa:	e486                	sd	ra,72(sp)
    800040fc:	e0a2                	sd	s0,64(sp)
    800040fe:	fc26                	sd	s1,56(sp)
    80004100:	f44e                	sd	s3,40(sp)
    80004102:	0880                	addi	s0,sp,80
    80004104:	84aa                	mv	s1,a0
    80004106:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    80004108:	fc6fd0ef          	jal	800018ce <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    8000410c:	409c                	lw	a5,0(s1)
    8000410e:	37f9                	addiw	a5,a5,-2
    80004110:	4705                	li	a4,1
    80004112:	04f76063          	bltu	a4,a5,80004152 <filestat+0x5a>
    80004116:	f84a                	sd	s2,48(sp)
    80004118:	892a                	mv	s2,a0
    ilock(f->ip);
    8000411a:	6c88                	ld	a0,24(s1)
    8000411c:	906ff0ef          	jal	80003222 <ilock>
    stati(f->ip, &st);
    80004120:	fb840593          	addi	a1,s0,-72
    80004124:	6c88                	ld	a0,24(s1)
    80004126:	c62ff0ef          	jal	80003588 <stati>
    iunlock(f->ip);
    8000412a:	6c88                	ld	a0,24(s1)
    8000412c:	9a4ff0ef          	jal	800032d0 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80004130:	46e1                	li	a3,24
    80004132:	fb840613          	addi	a2,s0,-72
    80004136:	85ce                	mv	a1,s3
    80004138:	05093503          	ld	a0,80(s2)
    8000413c:	ca6fd0ef          	jal	800015e2 <copyout>
    80004140:	41f5551b          	sraiw	a0,a0,0x1f
    80004144:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80004146:	60a6                	ld	ra,72(sp)
    80004148:	6406                	ld	s0,64(sp)
    8000414a:	74e2                	ld	s1,56(sp)
    8000414c:	79a2                	ld	s3,40(sp)
    8000414e:	6161                	addi	sp,sp,80
    80004150:	8082                	ret
  return -1;
    80004152:	557d                	li	a0,-1
    80004154:	bfcd                	j	80004146 <filestat+0x4e>

0000000080004156 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004156:	7179                	addi	sp,sp,-48
    80004158:	f406                	sd	ra,40(sp)
    8000415a:	f022                	sd	s0,32(sp)
    8000415c:	e84a                	sd	s2,16(sp)
    8000415e:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80004160:	00854783          	lbu	a5,8(a0)
    80004164:	cfc5                	beqz	a5,8000421c <fileread+0xc6>
    80004166:	ec26                	sd	s1,24(sp)
    80004168:	e44e                	sd	s3,8(sp)
    8000416a:	84aa                	mv	s1,a0
    8000416c:	89ae                	mv	s3,a1
    8000416e:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80004170:	411c                	lw	a5,0(a0)
    80004172:	4705                	li	a4,1
    80004174:	04e78563          	beq	a5,a4,800041be <fileread+0x68>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004178:	470d                	li	a4,3
    8000417a:	04e78763          	beq	a5,a4,800041c8 <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    8000417e:	4709                	li	a4,2
    80004180:	06e79863          	bne	a5,a4,800041f0 <fileread+0x9a>
    ilock(f->ip);
    80004184:	6d08                	ld	a0,24(a0)
    80004186:	89cff0ef          	jal	80003222 <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    8000418a:	874a                	mv	a4,s2
    8000418c:	5094                	lw	a3,32(s1)
    8000418e:	864e                	mv	a2,s3
    80004190:	4585                	li	a1,1
    80004192:	6c88                	ld	a0,24(s1)
    80004194:	c1eff0ef          	jal	800035b2 <readi>
    80004198:	892a                	mv	s2,a0
    8000419a:	00a05563          	blez	a0,800041a4 <fileread+0x4e>
      f->off += r;
    8000419e:	509c                	lw	a5,32(s1)
    800041a0:	9fa9                	addw	a5,a5,a0
    800041a2:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    800041a4:	6c88                	ld	a0,24(s1)
    800041a6:	92aff0ef          	jal	800032d0 <iunlock>
  } else {
    panic("fileread");
  }

  // Update global read count if bytes were successfully read
  if(r > 0) {
    800041aa:	05204963          	bgtz	s2,800041fc <fileread+0xa6>
    800041ae:	64e2                	ld	s1,24(sp)
    800041b0:	69a2                	ld	s3,8(sp)
    readcount.count += r;
    release(&readcount.lock);
  }

  return r;
}
    800041b2:	854a                	mv	a0,s2
    800041b4:	70a2                	ld	ra,40(sp)
    800041b6:	7402                	ld	s0,32(sp)
    800041b8:	6942                	ld	s2,16(sp)
    800041ba:	6145                	addi	sp,sp,48
    800041bc:	8082                	ret
    r = piperead(f->pipe, addr, n);
    800041be:	6908                	ld	a0,16(a0)
    800041c0:	3a0000ef          	jal	80004560 <piperead>
    800041c4:	892a                	mv	s2,a0
    800041c6:	b7d5                	j	800041aa <fileread+0x54>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    800041c8:	02451783          	lh	a5,36(a0)
    800041cc:	03079693          	slli	a3,a5,0x30
    800041d0:	92c1                	srli	a3,a3,0x30
    800041d2:	4725                	li	a4,9
    800041d4:	04d76663          	bltu	a4,a3,80004220 <fileread+0xca>
    800041d8:	0792                	slli	a5,a5,0x4
    800041da:	0001e717          	auipc	a4,0x1e
    800041de:	3a670713          	addi	a4,a4,934 # 80022580 <readcount>
    800041e2:	97ba                	add	a5,a5,a4
    800041e4:	739c                	ld	a5,32(a5)
    800041e6:	c3a9                	beqz	a5,80004228 <fileread+0xd2>
    r = devsw[f->major].read(1, addr, n);
    800041e8:	4505                	li	a0,1
    800041ea:	9782                	jalr	a5
    800041ec:	892a                	mv	s2,a0
    800041ee:	bf75                	j	800041aa <fileread+0x54>
    panic("fileread");
    800041f0:	00003517          	auipc	a0,0x3
    800041f4:	3c850513          	addi	a0,a0,968 # 800075b8 <etext+0x5b8>
    800041f8:	de8fc0ef          	jal	800007e0 <panic>
    acquire(&readcount.lock);
    800041fc:	0001e497          	auipc	s1,0x1e
    80004200:	38448493          	addi	s1,s1,900 # 80022580 <readcount>
    80004204:	8526                	mv	a0,s1
    80004206:	9c9fc0ef          	jal	80000bce <acquire>
    readcount.count += r;
    8000420a:	6c9c                	ld	a5,24(s1)
    8000420c:	97ca                	add	a5,a5,s2
    8000420e:	ec9c                	sd	a5,24(s1)
    release(&readcount.lock);
    80004210:	8526                	mv	a0,s1
    80004212:	a55fc0ef          	jal	80000c66 <release>
    80004216:	64e2                	ld	s1,24(sp)
    80004218:	69a2                	ld	s3,8(sp)
    8000421a:	bf61                	j	800041b2 <fileread+0x5c>
    return -1;
    8000421c:	597d                	li	s2,-1
    8000421e:	bf51                	j	800041b2 <fileread+0x5c>
      return -1;
    80004220:	597d                	li	s2,-1
    80004222:	64e2                	ld	s1,24(sp)
    80004224:	69a2                	ld	s3,8(sp)
    80004226:	b771                	j	800041b2 <fileread+0x5c>
    80004228:	597d                	li	s2,-1
    8000422a:	64e2                	ld	s1,24(sp)
    8000422c:	69a2                	ld	s3,8(sp)
    8000422e:	b751                	j	800041b2 <fileread+0x5c>

0000000080004230 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    80004230:	00954783          	lbu	a5,9(a0)
    80004234:	10078b63          	beqz	a5,8000434a <filewrite+0x11a>
{
    80004238:	715d                	addi	sp,sp,-80
    8000423a:	e486                	sd	ra,72(sp)
    8000423c:	e0a2                	sd	s0,64(sp)
    8000423e:	f84a                	sd	s2,48(sp)
    80004240:	f052                	sd	s4,32(sp)
    80004242:	e85a                	sd	s6,16(sp)
    80004244:	0880                	addi	s0,sp,80
    80004246:	892a                	mv	s2,a0
    80004248:	8b2e                	mv	s6,a1
    8000424a:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    8000424c:	411c                	lw	a5,0(a0)
    8000424e:	4705                	li	a4,1
    80004250:	02e78763          	beq	a5,a4,8000427e <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004254:	470d                	li	a4,3
    80004256:	02e78863          	beq	a5,a4,80004286 <filewrite+0x56>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    8000425a:	4709                	li	a4,2
    8000425c:	0ce79c63          	bne	a5,a4,80004334 <filewrite+0x104>
    80004260:	f44e                	sd	s3,40(sp)
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80004262:	0ac05863          	blez	a2,80004312 <filewrite+0xe2>
    80004266:	fc26                	sd	s1,56(sp)
    80004268:	ec56                	sd	s5,24(sp)
    8000426a:	e45e                	sd	s7,8(sp)
    8000426c:	e062                	sd	s8,0(sp)
    int i = 0;
    8000426e:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    80004270:	6b85                	lui	s7,0x1
    80004272:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80004276:	6c05                	lui	s8,0x1
    80004278:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    8000427c:	a8b5                	j	800042f8 <filewrite+0xc8>
    ret = pipewrite(f->pipe, addr, n);
    8000427e:	6908                	ld	a0,16(a0)
    80004280:	1fc000ef          	jal	8000447c <pipewrite>
    80004284:	a04d                	j	80004326 <filewrite+0xf6>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004286:	02451783          	lh	a5,36(a0)
    8000428a:	03079693          	slli	a3,a5,0x30
    8000428e:	92c1                	srli	a3,a3,0x30
    80004290:	4725                	li	a4,9
    80004292:	0ad76e63          	bltu	a4,a3,8000434e <filewrite+0x11e>
    80004296:	0792                	slli	a5,a5,0x4
    80004298:	0001e717          	auipc	a4,0x1e
    8000429c:	2e870713          	addi	a4,a4,744 # 80022580 <readcount>
    800042a0:	97ba                	add	a5,a5,a4
    800042a2:	779c                	ld	a5,40(a5)
    800042a4:	c7dd                	beqz	a5,80004352 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    800042a6:	4505                	li	a0,1
    800042a8:	9782                	jalr	a5
    800042aa:	a8b5                	j	80004326 <filewrite+0xf6>
      if(n1 > max)
    800042ac:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    800042b0:	95dff0ef          	jal	80003c0c <begin_op>
      ilock(f->ip);
    800042b4:	01893503          	ld	a0,24(s2)
    800042b8:	f6bfe0ef          	jal	80003222 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800042bc:	8756                	mv	a4,s5
    800042be:	02092683          	lw	a3,32(s2)
    800042c2:	01698633          	add	a2,s3,s6
    800042c6:	4585                	li	a1,1
    800042c8:	01893503          	ld	a0,24(s2)
    800042cc:	be2ff0ef          	jal	800036ae <writei>
    800042d0:	84aa                	mv	s1,a0
    800042d2:	00a05763          	blez	a0,800042e0 <filewrite+0xb0>
        f->off += r;
    800042d6:	02092783          	lw	a5,32(s2)
    800042da:	9fa9                	addw	a5,a5,a0
    800042dc:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    800042e0:	01893503          	ld	a0,24(s2)
    800042e4:	fedfe0ef          	jal	800032d0 <iunlock>
      end_op();
    800042e8:	98fff0ef          	jal	80003c76 <end_op>

      if(r != n1){
    800042ec:	029a9563          	bne	s5,s1,80004316 <filewrite+0xe6>
        // error from writei
        break;
      }
      i += r;
    800042f0:	013489bb          	addw	s3,s1,s3
    while(i < n){
    800042f4:	0149da63          	bge	s3,s4,80004308 <filewrite+0xd8>
      int n1 = n - i;
    800042f8:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    800042fc:	0004879b          	sext.w	a5,s1
    80004300:	fafbd6e3          	bge	s7,a5,800042ac <filewrite+0x7c>
    80004304:	84e2                	mv	s1,s8
    80004306:	b75d                	j	800042ac <filewrite+0x7c>
    80004308:	74e2                	ld	s1,56(sp)
    8000430a:	6ae2                	ld	s5,24(sp)
    8000430c:	6ba2                	ld	s7,8(sp)
    8000430e:	6c02                	ld	s8,0(sp)
    80004310:	a039                	j	8000431e <filewrite+0xee>
    int i = 0;
    80004312:	4981                	li	s3,0
    80004314:	a029                	j	8000431e <filewrite+0xee>
    80004316:	74e2                	ld	s1,56(sp)
    80004318:	6ae2                	ld	s5,24(sp)
    8000431a:	6ba2                	ld	s7,8(sp)
    8000431c:	6c02                	ld	s8,0(sp)
    }
    ret = (i == n ? n : -1);
    8000431e:	033a1c63          	bne	s4,s3,80004356 <filewrite+0x126>
    80004322:	8552                	mv	a0,s4
    80004324:	79a2                	ld	s3,40(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004326:	60a6                	ld	ra,72(sp)
    80004328:	6406                	ld	s0,64(sp)
    8000432a:	7942                	ld	s2,48(sp)
    8000432c:	7a02                	ld	s4,32(sp)
    8000432e:	6b42                	ld	s6,16(sp)
    80004330:	6161                	addi	sp,sp,80
    80004332:	8082                	ret
    80004334:	fc26                	sd	s1,56(sp)
    80004336:	f44e                	sd	s3,40(sp)
    80004338:	ec56                	sd	s5,24(sp)
    8000433a:	e45e                	sd	s7,8(sp)
    8000433c:	e062                	sd	s8,0(sp)
    panic("filewrite");
    8000433e:	00003517          	auipc	a0,0x3
    80004342:	28a50513          	addi	a0,a0,650 # 800075c8 <etext+0x5c8>
    80004346:	c9afc0ef          	jal	800007e0 <panic>
    return -1;
    8000434a:	557d                	li	a0,-1
}
    8000434c:	8082                	ret
      return -1;
    8000434e:	557d                	li	a0,-1
    80004350:	bfd9                	j	80004326 <filewrite+0xf6>
    80004352:	557d                	li	a0,-1
    80004354:	bfc9                	j	80004326 <filewrite+0xf6>
    ret = (i == n ? n : -1);
    80004356:	557d                	li	a0,-1
    80004358:	79a2                	ld	s3,40(sp)
    8000435a:	b7f1                	j	80004326 <filewrite+0xf6>

000000008000435c <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    8000435c:	7179                	addi	sp,sp,-48
    8000435e:	f406                	sd	ra,40(sp)
    80004360:	f022                	sd	s0,32(sp)
    80004362:	ec26                	sd	s1,24(sp)
    80004364:	e052                	sd	s4,0(sp)
    80004366:	1800                	addi	s0,sp,48
    80004368:	84aa                	mv	s1,a0
    8000436a:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    8000436c:	0005b023          	sd	zero,0(a1)
    80004370:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004374:	c1fff0ef          	jal	80003f92 <filealloc>
    80004378:	e088                	sd	a0,0(s1)
    8000437a:	c549                	beqz	a0,80004404 <pipealloc+0xa8>
    8000437c:	c17ff0ef          	jal	80003f92 <filealloc>
    80004380:	00aa3023          	sd	a0,0(s4)
    80004384:	cd25                	beqz	a0,800043fc <pipealloc+0xa0>
    80004386:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80004388:	f76fc0ef          	jal	80000afe <kalloc>
    8000438c:	892a                	mv	s2,a0
    8000438e:	c12d                	beqz	a0,800043f0 <pipealloc+0x94>
    80004390:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004392:	4985                	li	s3,1
    80004394:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004398:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    8000439c:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    800043a0:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    800043a4:	00003597          	auipc	a1,0x3
    800043a8:	23458593          	addi	a1,a1,564 # 800075d8 <etext+0x5d8>
    800043ac:	fa2fc0ef          	jal	80000b4e <initlock>
  (*f0)->type = FD_PIPE;
    800043b0:	609c                	ld	a5,0(s1)
    800043b2:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    800043b6:	609c                	ld	a5,0(s1)
    800043b8:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    800043bc:	609c                	ld	a5,0(s1)
    800043be:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    800043c2:	609c                	ld	a5,0(s1)
    800043c4:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    800043c8:	000a3783          	ld	a5,0(s4)
    800043cc:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    800043d0:	000a3783          	ld	a5,0(s4)
    800043d4:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    800043d8:	000a3783          	ld	a5,0(s4)
    800043dc:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    800043e0:	000a3783          	ld	a5,0(s4)
    800043e4:	0127b823          	sd	s2,16(a5)
  return 0;
    800043e8:	4501                	li	a0,0
    800043ea:	6942                	ld	s2,16(sp)
    800043ec:	69a2                	ld	s3,8(sp)
    800043ee:	a01d                	j	80004414 <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    800043f0:	6088                	ld	a0,0(s1)
    800043f2:	c119                	beqz	a0,800043f8 <pipealloc+0x9c>
    800043f4:	6942                	ld	s2,16(sp)
    800043f6:	a029                	j	80004400 <pipealloc+0xa4>
    800043f8:	6942                	ld	s2,16(sp)
    800043fa:	a029                	j	80004404 <pipealloc+0xa8>
    800043fc:	6088                	ld	a0,0(s1)
    800043fe:	c10d                	beqz	a0,80004420 <pipealloc+0xc4>
    fileclose(*f0);
    80004400:	c37ff0ef          	jal	80004036 <fileclose>
  if(*f1)
    80004404:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004408:	557d                	li	a0,-1
  if(*f1)
    8000440a:	c789                	beqz	a5,80004414 <pipealloc+0xb8>
    fileclose(*f1);
    8000440c:	853e                	mv	a0,a5
    8000440e:	c29ff0ef          	jal	80004036 <fileclose>
  return -1;
    80004412:	557d                	li	a0,-1
}
    80004414:	70a2                	ld	ra,40(sp)
    80004416:	7402                	ld	s0,32(sp)
    80004418:	64e2                	ld	s1,24(sp)
    8000441a:	6a02                	ld	s4,0(sp)
    8000441c:	6145                	addi	sp,sp,48
    8000441e:	8082                	ret
  return -1;
    80004420:	557d                	li	a0,-1
    80004422:	bfcd                	j	80004414 <pipealloc+0xb8>

0000000080004424 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004424:	1101                	addi	sp,sp,-32
    80004426:	ec06                	sd	ra,24(sp)
    80004428:	e822                	sd	s0,16(sp)
    8000442a:	e426                	sd	s1,8(sp)
    8000442c:	e04a                	sd	s2,0(sp)
    8000442e:	1000                	addi	s0,sp,32
    80004430:	84aa                	mv	s1,a0
    80004432:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004434:	f9afc0ef          	jal	80000bce <acquire>
  if(writable){
    80004438:	02090763          	beqz	s2,80004466 <pipeclose+0x42>
    pi->writeopen = 0;
    8000443c:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004440:	21848513          	addi	a0,s1,536
    80004444:	af3fd0ef          	jal	80001f36 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    80004448:	2204b783          	ld	a5,544(s1)
    8000444c:	e785                	bnez	a5,80004474 <pipeclose+0x50>
    release(&pi->lock);
    8000444e:	8526                	mv	a0,s1
    80004450:	817fc0ef          	jal	80000c66 <release>
    kfree((char*)pi);
    80004454:	8526                	mv	a0,s1
    80004456:	dc6fc0ef          	jal	80000a1c <kfree>
  } else
    release(&pi->lock);
}
    8000445a:	60e2                	ld	ra,24(sp)
    8000445c:	6442                	ld	s0,16(sp)
    8000445e:	64a2                	ld	s1,8(sp)
    80004460:	6902                	ld	s2,0(sp)
    80004462:	6105                	addi	sp,sp,32
    80004464:	8082                	ret
    pi->readopen = 0;
    80004466:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    8000446a:	21c48513          	addi	a0,s1,540
    8000446e:	ac9fd0ef          	jal	80001f36 <wakeup>
    80004472:	bfd9                	j	80004448 <pipeclose+0x24>
    release(&pi->lock);
    80004474:	8526                	mv	a0,s1
    80004476:	ff0fc0ef          	jal	80000c66 <release>
}
    8000447a:	b7c5                	j	8000445a <pipeclose+0x36>

000000008000447c <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    8000447c:	711d                	addi	sp,sp,-96
    8000447e:	ec86                	sd	ra,88(sp)
    80004480:	e8a2                	sd	s0,80(sp)
    80004482:	e4a6                	sd	s1,72(sp)
    80004484:	e0ca                	sd	s2,64(sp)
    80004486:	fc4e                	sd	s3,56(sp)
    80004488:	f852                	sd	s4,48(sp)
    8000448a:	f456                	sd	s5,40(sp)
    8000448c:	1080                	addi	s0,sp,96
    8000448e:	84aa                	mv	s1,a0
    80004490:	8aae                	mv	s5,a1
    80004492:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004494:	c3afd0ef          	jal	800018ce <myproc>
    80004498:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    8000449a:	8526                	mv	a0,s1
    8000449c:	f32fc0ef          	jal	80000bce <acquire>
  while(i < n){
    800044a0:	0b405a63          	blez	s4,80004554 <pipewrite+0xd8>
    800044a4:	f05a                	sd	s6,32(sp)
    800044a6:	ec5e                	sd	s7,24(sp)
    800044a8:	e862                	sd	s8,16(sp)
  int i = 0;
    800044aa:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    800044ac:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    800044ae:	21848c13          	addi	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    800044b2:	21c48b93          	addi	s7,s1,540
    800044b6:	a81d                	j	800044ec <pipewrite+0x70>
      release(&pi->lock);
    800044b8:	8526                	mv	a0,s1
    800044ba:	facfc0ef          	jal	80000c66 <release>
      return -1;
    800044be:	597d                	li	s2,-1
    800044c0:	7b02                	ld	s6,32(sp)
    800044c2:	6be2                	ld	s7,24(sp)
    800044c4:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    800044c6:	854a                	mv	a0,s2
    800044c8:	60e6                	ld	ra,88(sp)
    800044ca:	6446                	ld	s0,80(sp)
    800044cc:	64a6                	ld	s1,72(sp)
    800044ce:	6906                	ld	s2,64(sp)
    800044d0:	79e2                	ld	s3,56(sp)
    800044d2:	7a42                	ld	s4,48(sp)
    800044d4:	7aa2                	ld	s5,40(sp)
    800044d6:	6125                	addi	sp,sp,96
    800044d8:	8082                	ret
      wakeup(&pi->nread);
    800044da:	8562                	mv	a0,s8
    800044dc:	a5bfd0ef          	jal	80001f36 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    800044e0:	85a6                	mv	a1,s1
    800044e2:	855e                	mv	a0,s7
    800044e4:	a07fd0ef          	jal	80001eea <sleep>
  while(i < n){
    800044e8:	05495b63          	bge	s2,s4,8000453e <pipewrite+0xc2>
    if(pi->readopen == 0 || killed(pr)){
    800044ec:	2204a783          	lw	a5,544(s1)
    800044f0:	d7e1                	beqz	a5,800044b8 <pipewrite+0x3c>
    800044f2:	854e                	mv	a0,s3
    800044f4:	c2ffd0ef          	jal	80002122 <killed>
    800044f8:	f161                	bnez	a0,800044b8 <pipewrite+0x3c>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    800044fa:	2184a783          	lw	a5,536(s1)
    800044fe:	21c4a703          	lw	a4,540(s1)
    80004502:	2007879b          	addiw	a5,a5,512
    80004506:	fcf70ae3          	beq	a4,a5,800044da <pipewrite+0x5e>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    8000450a:	4685                	li	a3,1
    8000450c:	01590633          	add	a2,s2,s5
    80004510:	faf40593          	addi	a1,s0,-81
    80004514:	0509b503          	ld	a0,80(s3)
    80004518:	9aefd0ef          	jal	800016c6 <copyin>
    8000451c:	03650e63          	beq	a0,s6,80004558 <pipewrite+0xdc>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004520:	21c4a783          	lw	a5,540(s1)
    80004524:	0017871b          	addiw	a4,a5,1
    80004528:	20e4ae23          	sw	a4,540(s1)
    8000452c:	1ff7f793          	andi	a5,a5,511
    80004530:	97a6                	add	a5,a5,s1
    80004532:	faf44703          	lbu	a4,-81(s0)
    80004536:	00e78c23          	sb	a4,24(a5)
      i++;
    8000453a:	2905                	addiw	s2,s2,1
    8000453c:	b775                	j	800044e8 <pipewrite+0x6c>
    8000453e:	7b02                	ld	s6,32(sp)
    80004540:	6be2                	ld	s7,24(sp)
    80004542:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    80004544:	21848513          	addi	a0,s1,536
    80004548:	9effd0ef          	jal	80001f36 <wakeup>
  release(&pi->lock);
    8000454c:	8526                	mv	a0,s1
    8000454e:	f18fc0ef          	jal	80000c66 <release>
  return i;
    80004552:	bf95                	j	800044c6 <pipewrite+0x4a>
  int i = 0;
    80004554:	4901                	li	s2,0
    80004556:	b7fd                	j	80004544 <pipewrite+0xc8>
    80004558:	7b02                	ld	s6,32(sp)
    8000455a:	6be2                	ld	s7,24(sp)
    8000455c:	6c42                	ld	s8,16(sp)
    8000455e:	b7dd                	j	80004544 <pipewrite+0xc8>

0000000080004560 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004560:	715d                	addi	sp,sp,-80
    80004562:	e486                	sd	ra,72(sp)
    80004564:	e0a2                	sd	s0,64(sp)
    80004566:	fc26                	sd	s1,56(sp)
    80004568:	f84a                	sd	s2,48(sp)
    8000456a:	f44e                	sd	s3,40(sp)
    8000456c:	f052                	sd	s4,32(sp)
    8000456e:	ec56                	sd	s5,24(sp)
    80004570:	0880                	addi	s0,sp,80
    80004572:	84aa                	mv	s1,a0
    80004574:	892e                	mv	s2,a1
    80004576:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004578:	b56fd0ef          	jal	800018ce <myproc>
    8000457c:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    8000457e:	8526                	mv	a0,s1
    80004580:	e4efc0ef          	jal	80000bce <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004584:	2184a703          	lw	a4,536(s1)
    80004588:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    8000458c:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004590:	02f71563          	bne	a4,a5,800045ba <piperead+0x5a>
    80004594:	2244a783          	lw	a5,548(s1)
    80004598:	cb85                	beqz	a5,800045c8 <piperead+0x68>
    if(killed(pr)){
    8000459a:	8552                	mv	a0,s4
    8000459c:	b87fd0ef          	jal	80002122 <killed>
    800045a0:	ed19                	bnez	a0,800045be <piperead+0x5e>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    800045a2:	85a6                	mv	a1,s1
    800045a4:	854e                	mv	a0,s3
    800045a6:	945fd0ef          	jal	80001eea <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800045aa:	2184a703          	lw	a4,536(s1)
    800045ae:	21c4a783          	lw	a5,540(s1)
    800045b2:	fef701e3          	beq	a4,a5,80004594 <piperead+0x34>
    800045b6:	e85a                	sd	s6,16(sp)
    800045b8:	a809                	j	800045ca <piperead+0x6a>
    800045ba:	e85a                	sd	s6,16(sp)
    800045bc:	a039                	j	800045ca <piperead+0x6a>
      release(&pi->lock);
    800045be:	8526                	mv	a0,s1
    800045c0:	ea6fc0ef          	jal	80000c66 <release>
      return -1;
    800045c4:	59fd                	li	s3,-1
    800045c6:	a8b1                	j	80004622 <piperead+0xc2>
    800045c8:	e85a                	sd	s6,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    800045ca:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    800045cc:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    800045ce:	05505263          	blez	s5,80004612 <piperead+0xb2>
    if(pi->nread == pi->nwrite)
    800045d2:	2184a783          	lw	a5,536(s1)
    800045d6:	21c4a703          	lw	a4,540(s1)
    800045da:	02f70c63          	beq	a4,a5,80004612 <piperead+0xb2>
    ch = pi->data[pi->nread++ % PIPESIZE];
    800045de:	0017871b          	addiw	a4,a5,1
    800045e2:	20e4ac23          	sw	a4,536(s1)
    800045e6:	1ff7f793          	andi	a5,a5,511
    800045ea:	97a6                	add	a5,a5,s1
    800045ec:	0187c783          	lbu	a5,24(a5)
    800045f0:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    800045f4:	4685                	li	a3,1
    800045f6:	fbf40613          	addi	a2,s0,-65
    800045fa:	85ca                	mv	a1,s2
    800045fc:	050a3503          	ld	a0,80(s4)
    80004600:	fe3fc0ef          	jal	800015e2 <copyout>
    80004604:	01650763          	beq	a0,s6,80004612 <piperead+0xb2>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004608:	2985                	addiw	s3,s3,1
    8000460a:	0905                	addi	s2,s2,1
    8000460c:	fd3a93e3          	bne	s5,s3,800045d2 <piperead+0x72>
    80004610:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80004612:	21c48513          	addi	a0,s1,540
    80004616:	921fd0ef          	jal	80001f36 <wakeup>
  release(&pi->lock);
    8000461a:	8526                	mv	a0,s1
    8000461c:	e4afc0ef          	jal	80000c66 <release>
    80004620:	6b42                	ld	s6,16(sp)
  return i;
}
    80004622:	854e                	mv	a0,s3
    80004624:	60a6                	ld	ra,72(sp)
    80004626:	6406                	ld	s0,64(sp)
    80004628:	74e2                	ld	s1,56(sp)
    8000462a:	7942                	ld	s2,48(sp)
    8000462c:	79a2                	ld	s3,40(sp)
    8000462e:	7a02                	ld	s4,32(sp)
    80004630:	6ae2                	ld	s5,24(sp)
    80004632:	6161                	addi	sp,sp,80
    80004634:	8082                	ret

0000000080004636 <flags2perm>:

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    80004636:	1141                	addi	sp,sp,-16
    80004638:	e422                	sd	s0,8(sp)
    8000463a:	0800                	addi	s0,sp,16
    8000463c:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    8000463e:	8905                	andi	a0,a0,1
    80004640:	050e                	slli	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    80004642:	8b89                	andi	a5,a5,2
    80004644:	c399                	beqz	a5,8000464a <flags2perm+0x14>
      perm |= PTE_W;
    80004646:	00456513          	ori	a0,a0,4
    return perm;
}
    8000464a:	6422                	ld	s0,8(sp)
    8000464c:	0141                	addi	sp,sp,16
    8000464e:	8082                	ret

0000000080004650 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004650:	df010113          	addi	sp,sp,-528
    80004654:	20113423          	sd	ra,520(sp)
    80004658:	20813023          	sd	s0,512(sp)
    8000465c:	ffa6                	sd	s1,504(sp)
    8000465e:	fbca                	sd	s2,496(sp)
    80004660:	0c00                	addi	s0,sp,528
    80004662:	892a                	mv	s2,a0
    80004664:	dea43c23          	sd	a0,-520(s0)
    80004668:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    8000466c:	a62fd0ef          	jal	800018ce <myproc>
    80004670:	84aa                	mv	s1,a0

  begin_op();
    80004672:	d9aff0ef          	jal	80003c0c <begin_op>

  // Open the executable file.
  if((ip = namei(path)) == 0){
    80004676:	854a                	mv	a0,s2
    80004678:	bc0ff0ef          	jal	80003a38 <namei>
    8000467c:	c931                	beqz	a0,800046d0 <kexec+0x80>
    8000467e:	f3d2                	sd	s4,480(sp)
    80004680:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004682:	ba1fe0ef          	jal	80003222 <ilock>

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004686:	04000713          	li	a4,64
    8000468a:	4681                	li	a3,0
    8000468c:	e5040613          	addi	a2,s0,-432
    80004690:	4581                	li	a1,0
    80004692:	8552                	mv	a0,s4
    80004694:	f1ffe0ef          	jal	800035b2 <readi>
    80004698:	04000793          	li	a5,64
    8000469c:	00f51a63          	bne	a0,a5,800046b0 <kexec+0x60>
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    800046a0:	e5042703          	lw	a4,-432(s0)
    800046a4:	464c47b7          	lui	a5,0x464c4
    800046a8:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    800046ac:	02f70663          	beq	a4,a5,800046d8 <kexec+0x88>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    800046b0:	8552                	mv	a0,s4
    800046b2:	d7bfe0ef          	jal	8000342c <iunlockput>
    end_op();
    800046b6:	dc0ff0ef          	jal	80003c76 <end_op>
  }
  return -1;
    800046ba:	557d                	li	a0,-1
    800046bc:	7a1e                	ld	s4,480(sp)
}
    800046be:	20813083          	ld	ra,520(sp)
    800046c2:	20013403          	ld	s0,512(sp)
    800046c6:	74fe                	ld	s1,504(sp)
    800046c8:	795e                	ld	s2,496(sp)
    800046ca:	21010113          	addi	sp,sp,528
    800046ce:	8082                	ret
    end_op();
    800046d0:	da6ff0ef          	jal	80003c76 <end_op>
    return -1;
    800046d4:	557d                	li	a0,-1
    800046d6:	b7e5                	j	800046be <kexec+0x6e>
    800046d8:	ebda                	sd	s6,464(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    800046da:	8526                	mv	a0,s1
    800046dc:	af8fd0ef          	jal	800019d4 <proc_pagetable>
    800046e0:	8b2a                	mv	s6,a0
    800046e2:	2c050b63          	beqz	a0,800049b8 <kexec+0x368>
    800046e6:	f7ce                	sd	s3,488(sp)
    800046e8:	efd6                	sd	s5,472(sp)
    800046ea:	e7de                	sd	s7,456(sp)
    800046ec:	e3e2                	sd	s8,448(sp)
    800046ee:	ff66                	sd	s9,440(sp)
    800046f0:	fb6a                	sd	s10,432(sp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800046f2:	e7042d03          	lw	s10,-400(s0)
    800046f6:	e8845783          	lhu	a5,-376(s0)
    800046fa:	12078963          	beqz	a5,8000482c <kexec+0x1dc>
    800046fe:	f76e                	sd	s11,424(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004700:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004702:	4d81                	li	s11,0
    if(ph.vaddr % PGSIZE != 0)
    80004704:	6c85                	lui	s9,0x1
    80004706:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    8000470a:	def43823          	sd	a5,-528(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    8000470e:	6a85                	lui	s5,0x1
    80004710:	a085                	j	80004770 <kexec+0x120>
      panic("loadseg: address should exist");
    80004712:	00003517          	auipc	a0,0x3
    80004716:	ece50513          	addi	a0,a0,-306 # 800075e0 <etext+0x5e0>
    8000471a:	8c6fc0ef          	jal	800007e0 <panic>
    if(sz - i < PGSIZE)
    8000471e:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    80004720:	8726                	mv	a4,s1
    80004722:	012c06bb          	addw	a3,s8,s2
    80004726:	4581                	li	a1,0
    80004728:	8552                	mv	a0,s4
    8000472a:	e89fe0ef          	jal	800035b2 <readi>
    8000472e:	2501                	sext.w	a0,a0
    80004730:	24a49a63          	bne	s1,a0,80004984 <kexec+0x334>
  for(i = 0; i < sz; i += PGSIZE){
    80004734:	012a893b          	addw	s2,s5,s2
    80004738:	03397363          	bgeu	s2,s3,8000475e <kexec+0x10e>
    pa = walkaddr(pagetable, va + i);
    8000473c:	02091593          	slli	a1,s2,0x20
    80004740:	9181                	srli	a1,a1,0x20
    80004742:	95de                	add	a1,a1,s7
    80004744:	855a                	mv	a0,s6
    80004746:	86bfc0ef          	jal	80000fb0 <walkaddr>
    8000474a:	862a                	mv	a2,a0
    if(pa == 0)
    8000474c:	d179                	beqz	a0,80004712 <kexec+0xc2>
    if(sz - i < PGSIZE)
    8000474e:	412984bb          	subw	s1,s3,s2
    80004752:	0004879b          	sext.w	a5,s1
    80004756:	fcfcf4e3          	bgeu	s9,a5,8000471e <kexec+0xce>
    8000475a:	84d6                	mv	s1,s5
    8000475c:	b7c9                	j	8000471e <kexec+0xce>
    sz = sz1;
    8000475e:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004762:	2d85                	addiw	s11,s11,1
    80004764:	038d0d1b          	addiw	s10,s10,56 # 1038 <_entry-0x7fffefc8>
    80004768:	e8845783          	lhu	a5,-376(s0)
    8000476c:	08fdd063          	bge	s11,a5,800047ec <kexec+0x19c>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004770:	2d01                	sext.w	s10,s10
    80004772:	03800713          	li	a4,56
    80004776:	86ea                	mv	a3,s10
    80004778:	e1840613          	addi	a2,s0,-488
    8000477c:	4581                	li	a1,0
    8000477e:	8552                	mv	a0,s4
    80004780:	e33fe0ef          	jal	800035b2 <readi>
    80004784:	03800793          	li	a5,56
    80004788:	1cf51663          	bne	a0,a5,80004954 <kexec+0x304>
    if(ph.type != ELF_PROG_LOAD)
    8000478c:	e1842783          	lw	a5,-488(s0)
    80004790:	4705                	li	a4,1
    80004792:	fce798e3          	bne	a5,a4,80004762 <kexec+0x112>
    if(ph.memsz < ph.filesz)
    80004796:	e4043483          	ld	s1,-448(s0)
    8000479a:	e3843783          	ld	a5,-456(s0)
    8000479e:	1af4ef63          	bltu	s1,a5,8000495c <kexec+0x30c>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    800047a2:	e2843783          	ld	a5,-472(s0)
    800047a6:	94be                	add	s1,s1,a5
    800047a8:	1af4ee63          	bltu	s1,a5,80004964 <kexec+0x314>
    if(ph.vaddr % PGSIZE != 0)
    800047ac:	df043703          	ld	a4,-528(s0)
    800047b0:	8ff9                	and	a5,a5,a4
    800047b2:	1a079d63          	bnez	a5,8000496c <kexec+0x31c>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    800047b6:	e1c42503          	lw	a0,-484(s0)
    800047ba:	e7dff0ef          	jal	80004636 <flags2perm>
    800047be:	86aa                	mv	a3,a0
    800047c0:	8626                	mv	a2,s1
    800047c2:	85ca                	mv	a1,s2
    800047c4:	855a                	mv	a0,s6
    800047c6:	ac3fc0ef          	jal	80001288 <uvmalloc>
    800047ca:	e0a43423          	sd	a0,-504(s0)
    800047ce:	1a050363          	beqz	a0,80004974 <kexec+0x324>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    800047d2:	e2843b83          	ld	s7,-472(s0)
    800047d6:	e2042c03          	lw	s8,-480(s0)
    800047da:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    800047de:	00098463          	beqz	s3,800047e6 <kexec+0x196>
    800047e2:	4901                	li	s2,0
    800047e4:	bfa1                	j	8000473c <kexec+0xec>
    sz = sz1;
    800047e6:	e0843903          	ld	s2,-504(s0)
    800047ea:	bfa5                	j	80004762 <kexec+0x112>
    800047ec:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    800047ee:	8552                	mv	a0,s4
    800047f0:	c3dfe0ef          	jal	8000342c <iunlockput>
  end_op();
    800047f4:	c82ff0ef          	jal	80003c76 <end_op>
  p = myproc();
    800047f8:	8d6fd0ef          	jal	800018ce <myproc>
    800047fc:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    800047fe:	04853c83          	ld	s9,72(a0)
  sz = PGROUNDUP(sz);
    80004802:	6985                	lui	s3,0x1
    80004804:	19fd                	addi	s3,s3,-1 # fff <_entry-0x7ffff001>
    80004806:	99ca                	add	s3,s3,s2
    80004808:	77fd                	lui	a5,0xfffff
    8000480a:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    8000480e:	4691                	li	a3,4
    80004810:	6609                	lui	a2,0x2
    80004812:	964e                	add	a2,a2,s3
    80004814:	85ce                	mv	a1,s3
    80004816:	855a                	mv	a0,s6
    80004818:	a71fc0ef          	jal	80001288 <uvmalloc>
    8000481c:	892a                	mv	s2,a0
    8000481e:	e0a43423          	sd	a0,-504(s0)
    80004822:	e519                	bnez	a0,80004830 <kexec+0x1e0>
  if(pagetable)
    80004824:	e1343423          	sd	s3,-504(s0)
    80004828:	4a01                	li	s4,0
    8000482a:	aab1                	j	80004986 <kexec+0x336>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    8000482c:	4901                	li	s2,0
    8000482e:	b7c1                	j	800047ee <kexec+0x19e>
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
    80004830:	75f9                	lui	a1,0xffffe
    80004832:	95aa                	add	a1,a1,a0
    80004834:	855a                	mv	a0,s6
    80004836:	c29fc0ef          	jal	8000145e <uvmclear>
  stackbase = sp - USERSTACK*PGSIZE;
    8000483a:	7bfd                	lui	s7,0xfffff
    8000483c:	9bca                	add	s7,s7,s2
  for(argc = 0; argv[argc]; argc++) {
    8000483e:	e0043783          	ld	a5,-512(s0)
    80004842:	6388                	ld	a0,0(a5)
    80004844:	cd39                	beqz	a0,800048a2 <kexec+0x252>
    80004846:	e9040993          	addi	s3,s0,-368
    8000484a:	f9040c13          	addi	s8,s0,-112
    8000484e:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    80004850:	dc2fc0ef          	jal	80000e12 <strlen>
    80004854:	0015079b          	addiw	a5,a0,1
    80004858:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    8000485c:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    80004860:	11796e63          	bltu	s2,s7,8000497c <kexec+0x32c>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004864:	e0043d03          	ld	s10,-512(s0)
    80004868:	000d3a03          	ld	s4,0(s10)
    8000486c:	8552                	mv	a0,s4
    8000486e:	da4fc0ef          	jal	80000e12 <strlen>
    80004872:	0015069b          	addiw	a3,a0,1
    80004876:	8652                	mv	a2,s4
    80004878:	85ca                	mv	a1,s2
    8000487a:	855a                	mv	a0,s6
    8000487c:	d67fc0ef          	jal	800015e2 <copyout>
    80004880:	10054063          	bltz	a0,80004980 <kexec+0x330>
    ustack[argc] = sp;
    80004884:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80004888:	0485                	addi	s1,s1,1
    8000488a:	008d0793          	addi	a5,s10,8
    8000488e:	e0f43023          	sd	a5,-512(s0)
    80004892:	008d3503          	ld	a0,8(s10)
    80004896:	c909                	beqz	a0,800048a8 <kexec+0x258>
    if(argc >= MAXARG)
    80004898:	09a1                	addi	s3,s3,8
    8000489a:	fb899be3          	bne	s3,s8,80004850 <kexec+0x200>
  ip = 0;
    8000489e:	4a01                	li	s4,0
    800048a0:	a0dd                	j	80004986 <kexec+0x336>
  sp = sz;
    800048a2:	e0843903          	ld	s2,-504(s0)
  for(argc = 0; argv[argc]; argc++) {
    800048a6:	4481                	li	s1,0
  ustack[argc] = 0;
    800048a8:	00349793          	slli	a5,s1,0x3
    800048ac:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffdb858>
    800048b0:	97a2                	add	a5,a5,s0
    800048b2:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    800048b6:	00148693          	addi	a3,s1,1
    800048ba:	068e                	slli	a3,a3,0x3
    800048bc:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    800048c0:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    800048c4:	e0843983          	ld	s3,-504(s0)
  if(sp < stackbase)
    800048c8:	f5796ee3          	bltu	s2,s7,80004824 <kexec+0x1d4>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    800048cc:	e9040613          	addi	a2,s0,-368
    800048d0:	85ca                	mv	a1,s2
    800048d2:	855a                	mv	a0,s6
    800048d4:	d0ffc0ef          	jal	800015e2 <copyout>
    800048d8:	0e054263          	bltz	a0,800049bc <kexec+0x36c>
  p->trapframe->a1 = sp;
    800048dc:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    800048e0:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    800048e4:	df843783          	ld	a5,-520(s0)
    800048e8:	0007c703          	lbu	a4,0(a5)
    800048ec:	cf11                	beqz	a4,80004908 <kexec+0x2b8>
    800048ee:	0785                	addi	a5,a5,1
    if(*s == '/')
    800048f0:	02f00693          	li	a3,47
    800048f4:	a039                	j	80004902 <kexec+0x2b2>
      last = s+1;
    800048f6:	def43c23          	sd	a5,-520(s0)
  for(last=s=path; *s; s++)
    800048fa:	0785                	addi	a5,a5,1
    800048fc:	fff7c703          	lbu	a4,-1(a5)
    80004900:	c701                	beqz	a4,80004908 <kexec+0x2b8>
    if(*s == '/')
    80004902:	fed71ce3          	bne	a4,a3,800048fa <kexec+0x2aa>
    80004906:	bfc5                	j	800048f6 <kexec+0x2a6>
  safestrcpy(p->name, last, sizeof(p->name));
    80004908:	4641                	li	a2,16
    8000490a:	df843583          	ld	a1,-520(s0)
    8000490e:	158a8513          	addi	a0,s5,344
    80004912:	ccefc0ef          	jal	80000de0 <safestrcpy>
  oldpagetable = p->pagetable;
    80004916:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    8000491a:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    8000491e:	e0843783          	ld	a5,-504(s0)
    80004922:	04fab423          	sd	a5,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    80004926:	058ab783          	ld	a5,88(s5)
    8000492a:	e6843703          	ld	a4,-408(s0)
    8000492e:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80004930:	058ab783          	ld	a5,88(s5)
    80004934:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004938:	85e6                	mv	a1,s9
    8000493a:	91efd0ef          	jal	80001a58 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    8000493e:	0004851b          	sext.w	a0,s1
    80004942:	79be                	ld	s3,488(sp)
    80004944:	7a1e                	ld	s4,480(sp)
    80004946:	6afe                	ld	s5,472(sp)
    80004948:	6b5e                	ld	s6,464(sp)
    8000494a:	6bbe                	ld	s7,456(sp)
    8000494c:	6c1e                	ld	s8,448(sp)
    8000494e:	7cfa                	ld	s9,440(sp)
    80004950:	7d5a                	ld	s10,432(sp)
    80004952:	b3b5                	j	800046be <kexec+0x6e>
    80004954:	e1243423          	sd	s2,-504(s0)
    80004958:	7dba                	ld	s11,424(sp)
    8000495a:	a035                	j	80004986 <kexec+0x336>
    8000495c:	e1243423          	sd	s2,-504(s0)
    80004960:	7dba                	ld	s11,424(sp)
    80004962:	a015                	j	80004986 <kexec+0x336>
    80004964:	e1243423          	sd	s2,-504(s0)
    80004968:	7dba                	ld	s11,424(sp)
    8000496a:	a831                	j	80004986 <kexec+0x336>
    8000496c:	e1243423          	sd	s2,-504(s0)
    80004970:	7dba                	ld	s11,424(sp)
    80004972:	a811                	j	80004986 <kexec+0x336>
    80004974:	e1243423          	sd	s2,-504(s0)
    80004978:	7dba                	ld	s11,424(sp)
    8000497a:	a031                	j	80004986 <kexec+0x336>
  ip = 0;
    8000497c:	4a01                	li	s4,0
    8000497e:	a021                	j	80004986 <kexec+0x336>
    80004980:	4a01                	li	s4,0
  if(pagetable)
    80004982:	a011                	j	80004986 <kexec+0x336>
    80004984:	7dba                	ld	s11,424(sp)
    proc_freepagetable(pagetable, sz);
    80004986:	e0843583          	ld	a1,-504(s0)
    8000498a:	855a                	mv	a0,s6
    8000498c:	8ccfd0ef          	jal	80001a58 <proc_freepagetable>
  return -1;
    80004990:	557d                	li	a0,-1
  if(ip){
    80004992:	000a1b63          	bnez	s4,800049a8 <kexec+0x358>
    80004996:	79be                	ld	s3,488(sp)
    80004998:	7a1e                	ld	s4,480(sp)
    8000499a:	6afe                	ld	s5,472(sp)
    8000499c:	6b5e                	ld	s6,464(sp)
    8000499e:	6bbe                	ld	s7,456(sp)
    800049a0:	6c1e                	ld	s8,448(sp)
    800049a2:	7cfa                	ld	s9,440(sp)
    800049a4:	7d5a                	ld	s10,432(sp)
    800049a6:	bb21                	j	800046be <kexec+0x6e>
    800049a8:	79be                	ld	s3,488(sp)
    800049aa:	6afe                	ld	s5,472(sp)
    800049ac:	6b5e                	ld	s6,464(sp)
    800049ae:	6bbe                	ld	s7,456(sp)
    800049b0:	6c1e                	ld	s8,448(sp)
    800049b2:	7cfa                	ld	s9,440(sp)
    800049b4:	7d5a                	ld	s10,432(sp)
    800049b6:	b9ed                	j	800046b0 <kexec+0x60>
    800049b8:	6b5e                	ld	s6,464(sp)
    800049ba:	b9dd                	j	800046b0 <kexec+0x60>
  sz = sz1;
    800049bc:	e0843983          	ld	s3,-504(s0)
    800049c0:	b595                	j	80004824 <kexec+0x1d4>

00000000800049c2 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    800049c2:	7179                	addi	sp,sp,-48
    800049c4:	f406                	sd	ra,40(sp)
    800049c6:	f022                	sd	s0,32(sp)
    800049c8:	ec26                	sd	s1,24(sp)
    800049ca:	e84a                	sd	s2,16(sp)
    800049cc:	1800                	addi	s0,sp,48
    800049ce:	892e                	mv	s2,a1
    800049d0:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    800049d2:	fdc40593          	addi	a1,s0,-36
    800049d6:	e27fd0ef          	jal	800027fc <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    800049da:	fdc42703          	lw	a4,-36(s0)
    800049de:	47bd                	li	a5,15
    800049e0:	02e7e963          	bltu	a5,a4,80004a12 <argfd+0x50>
    800049e4:	eebfc0ef          	jal	800018ce <myproc>
    800049e8:	fdc42703          	lw	a4,-36(s0)
    800049ec:	01a70793          	addi	a5,a4,26
    800049f0:	078e                	slli	a5,a5,0x3
    800049f2:	953e                	add	a0,a0,a5
    800049f4:	611c                	ld	a5,0(a0)
    800049f6:	c385                	beqz	a5,80004a16 <argfd+0x54>
    return -1;
  if(pfd)
    800049f8:	00090463          	beqz	s2,80004a00 <argfd+0x3e>
    *pfd = fd;
    800049fc:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80004a00:	4501                	li	a0,0
  if(pf)
    80004a02:	c091                	beqz	s1,80004a06 <argfd+0x44>
    *pf = f;
    80004a04:	e09c                	sd	a5,0(s1)
}
    80004a06:	70a2                	ld	ra,40(sp)
    80004a08:	7402                	ld	s0,32(sp)
    80004a0a:	64e2                	ld	s1,24(sp)
    80004a0c:	6942                	ld	s2,16(sp)
    80004a0e:	6145                	addi	sp,sp,48
    80004a10:	8082                	ret
    return -1;
    80004a12:	557d                	li	a0,-1
    80004a14:	bfcd                	j	80004a06 <argfd+0x44>
    80004a16:	557d                	li	a0,-1
    80004a18:	b7fd                	j	80004a06 <argfd+0x44>

0000000080004a1a <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004a1a:	1101                	addi	sp,sp,-32
    80004a1c:	ec06                	sd	ra,24(sp)
    80004a1e:	e822                	sd	s0,16(sp)
    80004a20:	e426                	sd	s1,8(sp)
    80004a22:	1000                	addi	s0,sp,32
    80004a24:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004a26:	ea9fc0ef          	jal	800018ce <myproc>
    80004a2a:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80004a2c:	0d050793          	addi	a5,a0,208
    80004a30:	4501                	li	a0,0
    80004a32:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80004a34:	6398                	ld	a4,0(a5)
    80004a36:	cb19                	beqz	a4,80004a4c <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80004a38:	2505                	addiw	a0,a0,1
    80004a3a:	07a1                	addi	a5,a5,8
    80004a3c:	fed51ce3          	bne	a0,a3,80004a34 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004a40:	557d                	li	a0,-1
}
    80004a42:	60e2                	ld	ra,24(sp)
    80004a44:	6442                	ld	s0,16(sp)
    80004a46:	64a2                	ld	s1,8(sp)
    80004a48:	6105                	addi	sp,sp,32
    80004a4a:	8082                	ret
      p->ofile[fd] = f;
    80004a4c:	01a50793          	addi	a5,a0,26
    80004a50:	078e                	slli	a5,a5,0x3
    80004a52:	963e                	add	a2,a2,a5
    80004a54:	e204                	sd	s1,0(a2)
      return fd;
    80004a56:	b7f5                	j	80004a42 <fdalloc+0x28>

0000000080004a58 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80004a58:	715d                	addi	sp,sp,-80
    80004a5a:	e486                	sd	ra,72(sp)
    80004a5c:	e0a2                	sd	s0,64(sp)
    80004a5e:	fc26                	sd	s1,56(sp)
    80004a60:	f84a                	sd	s2,48(sp)
    80004a62:	f44e                	sd	s3,40(sp)
    80004a64:	ec56                	sd	s5,24(sp)
    80004a66:	e85a                	sd	s6,16(sp)
    80004a68:	0880                	addi	s0,sp,80
    80004a6a:	8b2e                	mv	s6,a1
    80004a6c:	89b2                	mv	s3,a2
    80004a6e:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80004a70:	fb040593          	addi	a1,s0,-80
    80004a74:	fdffe0ef          	jal	80003a52 <nameiparent>
    80004a78:	84aa                	mv	s1,a0
    80004a7a:	10050a63          	beqz	a0,80004b8e <create+0x136>
    return 0;

  ilock(dp);
    80004a7e:	fa4fe0ef          	jal	80003222 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80004a82:	4601                	li	a2,0
    80004a84:	fb040593          	addi	a1,s0,-80
    80004a88:	8526                	mv	a0,s1
    80004a8a:	d49fe0ef          	jal	800037d2 <dirlookup>
    80004a8e:	8aaa                	mv	s5,a0
    80004a90:	c129                	beqz	a0,80004ad2 <create+0x7a>
    iunlockput(dp);
    80004a92:	8526                	mv	a0,s1
    80004a94:	999fe0ef          	jal	8000342c <iunlockput>
    ilock(ip);
    80004a98:	8556                	mv	a0,s5
    80004a9a:	f88fe0ef          	jal	80003222 <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004a9e:	4789                	li	a5,2
    80004aa0:	02fb1463          	bne	s6,a5,80004ac8 <create+0x70>
    80004aa4:	044ad783          	lhu	a5,68(s5)
    80004aa8:	37f9                	addiw	a5,a5,-2
    80004aaa:	17c2                	slli	a5,a5,0x30
    80004aac:	93c1                	srli	a5,a5,0x30
    80004aae:	4705                	li	a4,1
    80004ab0:	00f76c63          	bltu	a4,a5,80004ac8 <create+0x70>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004ab4:	8556                	mv	a0,s5
    80004ab6:	60a6                	ld	ra,72(sp)
    80004ab8:	6406                	ld	s0,64(sp)
    80004aba:	74e2                	ld	s1,56(sp)
    80004abc:	7942                	ld	s2,48(sp)
    80004abe:	79a2                	ld	s3,40(sp)
    80004ac0:	6ae2                	ld	s5,24(sp)
    80004ac2:	6b42                	ld	s6,16(sp)
    80004ac4:	6161                	addi	sp,sp,80
    80004ac6:	8082                	ret
    iunlockput(ip);
    80004ac8:	8556                	mv	a0,s5
    80004aca:	963fe0ef          	jal	8000342c <iunlockput>
    return 0;
    80004ace:	4a81                	li	s5,0
    80004ad0:	b7d5                	j	80004ab4 <create+0x5c>
    80004ad2:	f052                	sd	s4,32(sp)
  if((ip = ialloc(dp->dev, type)) == 0){
    80004ad4:	85da                	mv	a1,s6
    80004ad6:	4088                	lw	a0,0(s1)
    80004ad8:	ddafe0ef          	jal	800030b2 <ialloc>
    80004adc:	8a2a                	mv	s4,a0
    80004ade:	cd15                	beqz	a0,80004b1a <create+0xc2>
  ilock(ip);
    80004ae0:	f42fe0ef          	jal	80003222 <ilock>
  ip->major = major;
    80004ae4:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    80004ae8:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    80004aec:	4905                	li	s2,1
    80004aee:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    80004af2:	8552                	mv	a0,s4
    80004af4:	e7afe0ef          	jal	8000316e <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80004af8:	032b0763          	beq	s6,s2,80004b26 <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    80004afc:	004a2603          	lw	a2,4(s4)
    80004b00:	fb040593          	addi	a1,s0,-80
    80004b04:	8526                	mv	a0,s1
    80004b06:	e99fe0ef          	jal	8000399e <dirlink>
    80004b0a:	06054563          	bltz	a0,80004b74 <create+0x11c>
  iunlockput(dp);
    80004b0e:	8526                	mv	a0,s1
    80004b10:	91dfe0ef          	jal	8000342c <iunlockput>
  return ip;
    80004b14:	8ad2                	mv	s5,s4
    80004b16:	7a02                	ld	s4,32(sp)
    80004b18:	bf71                	j	80004ab4 <create+0x5c>
    iunlockput(dp);
    80004b1a:	8526                	mv	a0,s1
    80004b1c:	911fe0ef          	jal	8000342c <iunlockput>
    return 0;
    80004b20:	8ad2                	mv	s5,s4
    80004b22:	7a02                	ld	s4,32(sp)
    80004b24:	bf41                	j	80004ab4 <create+0x5c>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004b26:	004a2603          	lw	a2,4(s4)
    80004b2a:	00003597          	auipc	a1,0x3
    80004b2e:	ad658593          	addi	a1,a1,-1322 # 80007600 <etext+0x600>
    80004b32:	8552                	mv	a0,s4
    80004b34:	e6bfe0ef          	jal	8000399e <dirlink>
    80004b38:	02054e63          	bltz	a0,80004b74 <create+0x11c>
    80004b3c:	40d0                	lw	a2,4(s1)
    80004b3e:	00003597          	auipc	a1,0x3
    80004b42:	aca58593          	addi	a1,a1,-1334 # 80007608 <etext+0x608>
    80004b46:	8552                	mv	a0,s4
    80004b48:	e57fe0ef          	jal	8000399e <dirlink>
    80004b4c:	02054463          	bltz	a0,80004b74 <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    80004b50:	004a2603          	lw	a2,4(s4)
    80004b54:	fb040593          	addi	a1,s0,-80
    80004b58:	8526                	mv	a0,s1
    80004b5a:	e45fe0ef          	jal	8000399e <dirlink>
    80004b5e:	00054b63          	bltz	a0,80004b74 <create+0x11c>
    dp->nlink++;  // for ".."
    80004b62:	04a4d783          	lhu	a5,74(s1)
    80004b66:	2785                	addiw	a5,a5,1
    80004b68:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004b6c:	8526                	mv	a0,s1
    80004b6e:	e00fe0ef          	jal	8000316e <iupdate>
    80004b72:	bf71                	j	80004b0e <create+0xb6>
  ip->nlink = 0;
    80004b74:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    80004b78:	8552                	mv	a0,s4
    80004b7a:	df4fe0ef          	jal	8000316e <iupdate>
  iunlockput(ip);
    80004b7e:	8552                	mv	a0,s4
    80004b80:	8adfe0ef          	jal	8000342c <iunlockput>
  iunlockput(dp);
    80004b84:	8526                	mv	a0,s1
    80004b86:	8a7fe0ef          	jal	8000342c <iunlockput>
  return 0;
    80004b8a:	7a02                	ld	s4,32(sp)
    80004b8c:	b725                	j	80004ab4 <create+0x5c>
    return 0;
    80004b8e:	8aaa                	mv	s5,a0
    80004b90:	b715                	j	80004ab4 <create+0x5c>

0000000080004b92 <sys_dup>:
{
    80004b92:	7179                	addi	sp,sp,-48
    80004b94:	f406                	sd	ra,40(sp)
    80004b96:	f022                	sd	s0,32(sp)
    80004b98:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80004b9a:	fd840613          	addi	a2,s0,-40
    80004b9e:	4581                	li	a1,0
    80004ba0:	4501                	li	a0,0
    80004ba2:	e21ff0ef          	jal	800049c2 <argfd>
    return -1;
    80004ba6:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80004ba8:	02054363          	bltz	a0,80004bce <sys_dup+0x3c>
    80004bac:	ec26                	sd	s1,24(sp)
    80004bae:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80004bb0:	fd843903          	ld	s2,-40(s0)
    80004bb4:	854a                	mv	a0,s2
    80004bb6:	e65ff0ef          	jal	80004a1a <fdalloc>
    80004bba:	84aa                	mv	s1,a0
    return -1;
    80004bbc:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80004bbe:	00054d63          	bltz	a0,80004bd8 <sys_dup+0x46>
  filedup(f);
    80004bc2:	854a                	mv	a0,s2
    80004bc4:	c2cff0ef          	jal	80003ff0 <filedup>
  return fd;
    80004bc8:	87a6                	mv	a5,s1
    80004bca:	64e2                	ld	s1,24(sp)
    80004bcc:	6942                	ld	s2,16(sp)
}
    80004bce:	853e                	mv	a0,a5
    80004bd0:	70a2                	ld	ra,40(sp)
    80004bd2:	7402                	ld	s0,32(sp)
    80004bd4:	6145                	addi	sp,sp,48
    80004bd6:	8082                	ret
    80004bd8:	64e2                	ld	s1,24(sp)
    80004bda:	6942                	ld	s2,16(sp)
    80004bdc:	bfcd                	j	80004bce <sys_dup+0x3c>

0000000080004bde <sys_read>:
{
    80004bde:	7179                	addi	sp,sp,-48
    80004be0:	f406                	sd	ra,40(sp)
    80004be2:	f022                	sd	s0,32(sp)
    80004be4:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004be6:	fd840593          	addi	a1,s0,-40
    80004bea:	4505                	li	a0,1
    80004bec:	c2dfd0ef          	jal	80002818 <argaddr>
  argint(2, &n);
    80004bf0:	fe440593          	addi	a1,s0,-28
    80004bf4:	4509                	li	a0,2
    80004bf6:	c07fd0ef          	jal	800027fc <argint>
  if(argfd(0, 0, &f) < 0)
    80004bfa:	fe840613          	addi	a2,s0,-24
    80004bfe:	4581                	li	a1,0
    80004c00:	4501                	li	a0,0
    80004c02:	dc1ff0ef          	jal	800049c2 <argfd>
    80004c06:	87aa                	mv	a5,a0
    return -1;
    80004c08:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004c0a:	0007ca63          	bltz	a5,80004c1e <sys_read+0x40>
  return fileread(f, p, n);
    80004c0e:	fe442603          	lw	a2,-28(s0)
    80004c12:	fd843583          	ld	a1,-40(s0)
    80004c16:	fe843503          	ld	a0,-24(s0)
    80004c1a:	d3cff0ef          	jal	80004156 <fileread>
}
    80004c1e:	70a2                	ld	ra,40(sp)
    80004c20:	7402                	ld	s0,32(sp)
    80004c22:	6145                	addi	sp,sp,48
    80004c24:	8082                	ret

0000000080004c26 <sys_write>:
{
    80004c26:	7179                	addi	sp,sp,-48
    80004c28:	f406                	sd	ra,40(sp)
    80004c2a:	f022                	sd	s0,32(sp)
    80004c2c:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004c2e:	fd840593          	addi	a1,s0,-40
    80004c32:	4505                	li	a0,1
    80004c34:	be5fd0ef          	jal	80002818 <argaddr>
  argint(2, &n);
    80004c38:	fe440593          	addi	a1,s0,-28
    80004c3c:	4509                	li	a0,2
    80004c3e:	bbffd0ef          	jal	800027fc <argint>
  if(argfd(0, 0, &f) < 0)
    80004c42:	fe840613          	addi	a2,s0,-24
    80004c46:	4581                	li	a1,0
    80004c48:	4501                	li	a0,0
    80004c4a:	d79ff0ef          	jal	800049c2 <argfd>
    80004c4e:	87aa                	mv	a5,a0
    return -1;
    80004c50:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004c52:	0007ca63          	bltz	a5,80004c66 <sys_write+0x40>
  return filewrite(f, p, n);
    80004c56:	fe442603          	lw	a2,-28(s0)
    80004c5a:	fd843583          	ld	a1,-40(s0)
    80004c5e:	fe843503          	ld	a0,-24(s0)
    80004c62:	dceff0ef          	jal	80004230 <filewrite>
}
    80004c66:	70a2                	ld	ra,40(sp)
    80004c68:	7402                	ld	s0,32(sp)
    80004c6a:	6145                	addi	sp,sp,48
    80004c6c:	8082                	ret

0000000080004c6e <sys_close>:
{
    80004c6e:	1101                	addi	sp,sp,-32
    80004c70:	ec06                	sd	ra,24(sp)
    80004c72:	e822                	sd	s0,16(sp)
    80004c74:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80004c76:	fe040613          	addi	a2,s0,-32
    80004c7a:	fec40593          	addi	a1,s0,-20
    80004c7e:	4501                	li	a0,0
    80004c80:	d43ff0ef          	jal	800049c2 <argfd>
    return -1;
    80004c84:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80004c86:	02054063          	bltz	a0,80004ca6 <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80004c8a:	c45fc0ef          	jal	800018ce <myproc>
    80004c8e:	fec42783          	lw	a5,-20(s0)
    80004c92:	07e9                	addi	a5,a5,26
    80004c94:	078e                	slli	a5,a5,0x3
    80004c96:	953e                	add	a0,a0,a5
    80004c98:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004c9c:	fe043503          	ld	a0,-32(s0)
    80004ca0:	b96ff0ef          	jal	80004036 <fileclose>
  return 0;
    80004ca4:	4781                	li	a5,0
}
    80004ca6:	853e                	mv	a0,a5
    80004ca8:	60e2                	ld	ra,24(sp)
    80004caa:	6442                	ld	s0,16(sp)
    80004cac:	6105                	addi	sp,sp,32
    80004cae:	8082                	ret

0000000080004cb0 <sys_fstat>:
{
    80004cb0:	1101                	addi	sp,sp,-32
    80004cb2:	ec06                	sd	ra,24(sp)
    80004cb4:	e822                	sd	s0,16(sp)
    80004cb6:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004cb8:	fe040593          	addi	a1,s0,-32
    80004cbc:	4505                	li	a0,1
    80004cbe:	b5bfd0ef          	jal	80002818 <argaddr>
  if(argfd(0, 0, &f) < 0)
    80004cc2:	fe840613          	addi	a2,s0,-24
    80004cc6:	4581                	li	a1,0
    80004cc8:	4501                	li	a0,0
    80004cca:	cf9ff0ef          	jal	800049c2 <argfd>
    80004cce:	87aa                	mv	a5,a0
    return -1;
    80004cd0:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004cd2:	0007c863          	bltz	a5,80004ce2 <sys_fstat+0x32>
  return filestat(f, st);
    80004cd6:	fe043583          	ld	a1,-32(s0)
    80004cda:	fe843503          	ld	a0,-24(s0)
    80004cde:	c1aff0ef          	jal	800040f8 <filestat>
}
    80004ce2:	60e2                	ld	ra,24(sp)
    80004ce4:	6442                	ld	s0,16(sp)
    80004ce6:	6105                	addi	sp,sp,32
    80004ce8:	8082                	ret

0000000080004cea <sys_link>:
{
    80004cea:	7169                	addi	sp,sp,-304
    80004cec:	f606                	sd	ra,296(sp)
    80004cee:	f222                	sd	s0,288(sp)
    80004cf0:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004cf2:	08000613          	li	a2,128
    80004cf6:	ed040593          	addi	a1,s0,-304
    80004cfa:	4501                	li	a0,0
    80004cfc:	b39fd0ef          	jal	80002834 <argstr>
    return -1;
    80004d00:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004d02:	0c054e63          	bltz	a0,80004dde <sys_link+0xf4>
    80004d06:	08000613          	li	a2,128
    80004d0a:	f5040593          	addi	a1,s0,-176
    80004d0e:	4505                	li	a0,1
    80004d10:	b25fd0ef          	jal	80002834 <argstr>
    return -1;
    80004d14:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004d16:	0c054463          	bltz	a0,80004dde <sys_link+0xf4>
    80004d1a:	ee26                	sd	s1,280(sp)
  begin_op();
    80004d1c:	ef1fe0ef          	jal	80003c0c <begin_op>
  if((ip = namei(old)) == 0){
    80004d20:	ed040513          	addi	a0,s0,-304
    80004d24:	d15fe0ef          	jal	80003a38 <namei>
    80004d28:	84aa                	mv	s1,a0
    80004d2a:	c53d                	beqz	a0,80004d98 <sys_link+0xae>
  ilock(ip);
    80004d2c:	cf6fe0ef          	jal	80003222 <ilock>
  if(ip->type == T_DIR){
    80004d30:	04449703          	lh	a4,68(s1)
    80004d34:	4785                	li	a5,1
    80004d36:	06f70663          	beq	a4,a5,80004da2 <sys_link+0xb8>
    80004d3a:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80004d3c:	04a4d783          	lhu	a5,74(s1)
    80004d40:	2785                	addiw	a5,a5,1
    80004d42:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004d46:	8526                	mv	a0,s1
    80004d48:	c26fe0ef          	jal	8000316e <iupdate>
  iunlock(ip);
    80004d4c:	8526                	mv	a0,s1
    80004d4e:	d82fe0ef          	jal	800032d0 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80004d52:	fd040593          	addi	a1,s0,-48
    80004d56:	f5040513          	addi	a0,s0,-176
    80004d5a:	cf9fe0ef          	jal	80003a52 <nameiparent>
    80004d5e:	892a                	mv	s2,a0
    80004d60:	cd21                	beqz	a0,80004db8 <sys_link+0xce>
  ilock(dp);
    80004d62:	cc0fe0ef          	jal	80003222 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80004d66:	00092703          	lw	a4,0(s2)
    80004d6a:	409c                	lw	a5,0(s1)
    80004d6c:	04f71363          	bne	a4,a5,80004db2 <sys_link+0xc8>
    80004d70:	40d0                	lw	a2,4(s1)
    80004d72:	fd040593          	addi	a1,s0,-48
    80004d76:	854a                	mv	a0,s2
    80004d78:	c27fe0ef          	jal	8000399e <dirlink>
    80004d7c:	02054b63          	bltz	a0,80004db2 <sys_link+0xc8>
  iunlockput(dp);
    80004d80:	854a                	mv	a0,s2
    80004d82:	eaafe0ef          	jal	8000342c <iunlockput>
  iput(ip);
    80004d86:	8526                	mv	a0,s1
    80004d88:	e1cfe0ef          	jal	800033a4 <iput>
  end_op();
    80004d8c:	eebfe0ef          	jal	80003c76 <end_op>
  return 0;
    80004d90:	4781                	li	a5,0
    80004d92:	64f2                	ld	s1,280(sp)
    80004d94:	6952                	ld	s2,272(sp)
    80004d96:	a0a1                	j	80004dde <sys_link+0xf4>
    end_op();
    80004d98:	edffe0ef          	jal	80003c76 <end_op>
    return -1;
    80004d9c:	57fd                	li	a5,-1
    80004d9e:	64f2                	ld	s1,280(sp)
    80004da0:	a83d                	j	80004dde <sys_link+0xf4>
    iunlockput(ip);
    80004da2:	8526                	mv	a0,s1
    80004da4:	e88fe0ef          	jal	8000342c <iunlockput>
    end_op();
    80004da8:	ecffe0ef          	jal	80003c76 <end_op>
    return -1;
    80004dac:	57fd                	li	a5,-1
    80004dae:	64f2                	ld	s1,280(sp)
    80004db0:	a03d                	j	80004dde <sys_link+0xf4>
    iunlockput(dp);
    80004db2:	854a                	mv	a0,s2
    80004db4:	e78fe0ef          	jal	8000342c <iunlockput>
  ilock(ip);
    80004db8:	8526                	mv	a0,s1
    80004dba:	c68fe0ef          	jal	80003222 <ilock>
  ip->nlink--;
    80004dbe:	04a4d783          	lhu	a5,74(s1)
    80004dc2:	37fd                	addiw	a5,a5,-1
    80004dc4:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004dc8:	8526                	mv	a0,s1
    80004dca:	ba4fe0ef          	jal	8000316e <iupdate>
  iunlockput(ip);
    80004dce:	8526                	mv	a0,s1
    80004dd0:	e5cfe0ef          	jal	8000342c <iunlockput>
  end_op();
    80004dd4:	ea3fe0ef          	jal	80003c76 <end_op>
  return -1;
    80004dd8:	57fd                	li	a5,-1
    80004dda:	64f2                	ld	s1,280(sp)
    80004ddc:	6952                	ld	s2,272(sp)
}
    80004dde:	853e                	mv	a0,a5
    80004de0:	70b2                	ld	ra,296(sp)
    80004de2:	7412                	ld	s0,288(sp)
    80004de4:	6155                	addi	sp,sp,304
    80004de6:	8082                	ret

0000000080004de8 <sys_unlink>:
{
    80004de8:	7151                	addi	sp,sp,-240
    80004dea:	f586                	sd	ra,232(sp)
    80004dec:	f1a2                	sd	s0,224(sp)
    80004dee:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80004df0:	08000613          	li	a2,128
    80004df4:	f3040593          	addi	a1,s0,-208
    80004df8:	4501                	li	a0,0
    80004dfa:	a3bfd0ef          	jal	80002834 <argstr>
    80004dfe:	16054063          	bltz	a0,80004f5e <sys_unlink+0x176>
    80004e02:	eda6                	sd	s1,216(sp)
  begin_op();
    80004e04:	e09fe0ef          	jal	80003c0c <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80004e08:	fb040593          	addi	a1,s0,-80
    80004e0c:	f3040513          	addi	a0,s0,-208
    80004e10:	c43fe0ef          	jal	80003a52 <nameiparent>
    80004e14:	84aa                	mv	s1,a0
    80004e16:	c945                	beqz	a0,80004ec6 <sys_unlink+0xde>
  ilock(dp);
    80004e18:	c0afe0ef          	jal	80003222 <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80004e1c:	00002597          	auipc	a1,0x2
    80004e20:	7e458593          	addi	a1,a1,2020 # 80007600 <etext+0x600>
    80004e24:	fb040513          	addi	a0,s0,-80
    80004e28:	995fe0ef          	jal	800037bc <namecmp>
    80004e2c:	10050e63          	beqz	a0,80004f48 <sys_unlink+0x160>
    80004e30:	00002597          	auipc	a1,0x2
    80004e34:	7d858593          	addi	a1,a1,2008 # 80007608 <etext+0x608>
    80004e38:	fb040513          	addi	a0,s0,-80
    80004e3c:	981fe0ef          	jal	800037bc <namecmp>
    80004e40:	10050463          	beqz	a0,80004f48 <sys_unlink+0x160>
    80004e44:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    80004e46:	f2c40613          	addi	a2,s0,-212
    80004e4a:	fb040593          	addi	a1,s0,-80
    80004e4e:	8526                	mv	a0,s1
    80004e50:	983fe0ef          	jal	800037d2 <dirlookup>
    80004e54:	892a                	mv	s2,a0
    80004e56:	0e050863          	beqz	a0,80004f46 <sys_unlink+0x15e>
  ilock(ip);
    80004e5a:	bc8fe0ef          	jal	80003222 <ilock>
  if(ip->nlink < 1)
    80004e5e:	04a91783          	lh	a5,74(s2)
    80004e62:	06f05763          	blez	a5,80004ed0 <sys_unlink+0xe8>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80004e66:	04491703          	lh	a4,68(s2)
    80004e6a:	4785                	li	a5,1
    80004e6c:	06f70963          	beq	a4,a5,80004ede <sys_unlink+0xf6>
  memset(&de, 0, sizeof(de));
    80004e70:	4641                	li	a2,16
    80004e72:	4581                	li	a1,0
    80004e74:	fc040513          	addi	a0,s0,-64
    80004e78:	e2bfb0ef          	jal	80000ca2 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004e7c:	4741                	li	a4,16
    80004e7e:	f2c42683          	lw	a3,-212(s0)
    80004e82:	fc040613          	addi	a2,s0,-64
    80004e86:	4581                	li	a1,0
    80004e88:	8526                	mv	a0,s1
    80004e8a:	825fe0ef          	jal	800036ae <writei>
    80004e8e:	47c1                	li	a5,16
    80004e90:	08f51b63          	bne	a0,a5,80004f26 <sys_unlink+0x13e>
  if(ip->type == T_DIR){
    80004e94:	04491703          	lh	a4,68(s2)
    80004e98:	4785                	li	a5,1
    80004e9a:	08f70d63          	beq	a4,a5,80004f34 <sys_unlink+0x14c>
  iunlockput(dp);
    80004e9e:	8526                	mv	a0,s1
    80004ea0:	d8cfe0ef          	jal	8000342c <iunlockput>
  ip->nlink--;
    80004ea4:	04a95783          	lhu	a5,74(s2)
    80004ea8:	37fd                	addiw	a5,a5,-1
    80004eaa:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004eae:	854a                	mv	a0,s2
    80004eb0:	abefe0ef          	jal	8000316e <iupdate>
  iunlockput(ip);
    80004eb4:	854a                	mv	a0,s2
    80004eb6:	d76fe0ef          	jal	8000342c <iunlockput>
  end_op();
    80004eba:	dbdfe0ef          	jal	80003c76 <end_op>
  return 0;
    80004ebe:	4501                	li	a0,0
    80004ec0:	64ee                	ld	s1,216(sp)
    80004ec2:	694e                	ld	s2,208(sp)
    80004ec4:	a849                	j	80004f56 <sys_unlink+0x16e>
    end_op();
    80004ec6:	db1fe0ef          	jal	80003c76 <end_op>
    return -1;
    80004eca:	557d                	li	a0,-1
    80004ecc:	64ee                	ld	s1,216(sp)
    80004ece:	a061                	j	80004f56 <sys_unlink+0x16e>
    80004ed0:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    80004ed2:	00002517          	auipc	a0,0x2
    80004ed6:	73e50513          	addi	a0,a0,1854 # 80007610 <etext+0x610>
    80004eda:	907fb0ef          	jal	800007e0 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004ede:	04c92703          	lw	a4,76(s2)
    80004ee2:	02000793          	li	a5,32
    80004ee6:	f8e7f5e3          	bgeu	a5,a4,80004e70 <sys_unlink+0x88>
    80004eea:	e5ce                	sd	s3,200(sp)
    80004eec:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004ef0:	4741                	li	a4,16
    80004ef2:	86ce                	mv	a3,s3
    80004ef4:	f1840613          	addi	a2,s0,-232
    80004ef8:	4581                	li	a1,0
    80004efa:	854a                	mv	a0,s2
    80004efc:	eb6fe0ef          	jal	800035b2 <readi>
    80004f00:	47c1                	li	a5,16
    80004f02:	00f51c63          	bne	a0,a5,80004f1a <sys_unlink+0x132>
    if(de.inum != 0)
    80004f06:	f1845783          	lhu	a5,-232(s0)
    80004f0a:	efa1                	bnez	a5,80004f62 <sys_unlink+0x17a>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004f0c:	29c1                	addiw	s3,s3,16
    80004f0e:	04c92783          	lw	a5,76(s2)
    80004f12:	fcf9efe3          	bltu	s3,a5,80004ef0 <sys_unlink+0x108>
    80004f16:	69ae                	ld	s3,200(sp)
    80004f18:	bfa1                	j	80004e70 <sys_unlink+0x88>
      panic("isdirempty: readi");
    80004f1a:	00002517          	auipc	a0,0x2
    80004f1e:	70e50513          	addi	a0,a0,1806 # 80007628 <etext+0x628>
    80004f22:	8bffb0ef          	jal	800007e0 <panic>
    80004f26:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    80004f28:	00002517          	auipc	a0,0x2
    80004f2c:	71850513          	addi	a0,a0,1816 # 80007640 <etext+0x640>
    80004f30:	8b1fb0ef          	jal	800007e0 <panic>
    dp->nlink--;
    80004f34:	04a4d783          	lhu	a5,74(s1)
    80004f38:	37fd                	addiw	a5,a5,-1
    80004f3a:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004f3e:	8526                	mv	a0,s1
    80004f40:	a2efe0ef          	jal	8000316e <iupdate>
    80004f44:	bfa9                	j	80004e9e <sys_unlink+0xb6>
    80004f46:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    80004f48:	8526                	mv	a0,s1
    80004f4a:	ce2fe0ef          	jal	8000342c <iunlockput>
  end_op();
    80004f4e:	d29fe0ef          	jal	80003c76 <end_op>
  return -1;
    80004f52:	557d                	li	a0,-1
    80004f54:	64ee                	ld	s1,216(sp)
}
    80004f56:	70ae                	ld	ra,232(sp)
    80004f58:	740e                	ld	s0,224(sp)
    80004f5a:	616d                	addi	sp,sp,240
    80004f5c:	8082                	ret
    return -1;
    80004f5e:	557d                	li	a0,-1
    80004f60:	bfdd                	j	80004f56 <sys_unlink+0x16e>
    iunlockput(ip);
    80004f62:	854a                	mv	a0,s2
    80004f64:	cc8fe0ef          	jal	8000342c <iunlockput>
    goto bad;
    80004f68:	694e                	ld	s2,208(sp)
    80004f6a:	69ae                	ld	s3,200(sp)
    80004f6c:	bff1                	j	80004f48 <sys_unlink+0x160>

0000000080004f6e <sys_open>:

uint64
sys_open(void)
{
    80004f6e:	7131                	addi	sp,sp,-192
    80004f70:	fd06                	sd	ra,184(sp)
    80004f72:	f922                	sd	s0,176(sp)
    80004f74:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80004f76:	f4c40593          	addi	a1,s0,-180
    80004f7a:	4505                	li	a0,1
    80004f7c:	881fd0ef          	jal	800027fc <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    80004f80:	08000613          	li	a2,128
    80004f84:	f5040593          	addi	a1,s0,-176
    80004f88:	4501                	li	a0,0
    80004f8a:	8abfd0ef          	jal	80002834 <argstr>
    80004f8e:	87aa                	mv	a5,a0
    return -1;
    80004f90:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    80004f92:	0a07c263          	bltz	a5,80005036 <sys_open+0xc8>
    80004f96:	f526                	sd	s1,168(sp)

  begin_op();
    80004f98:	c75fe0ef          	jal	80003c0c <begin_op>

  if(omode & O_CREATE){
    80004f9c:	f4c42783          	lw	a5,-180(s0)
    80004fa0:	2007f793          	andi	a5,a5,512
    80004fa4:	c3d5                	beqz	a5,80005048 <sys_open+0xda>
    ip = create(path, T_FILE, 0, 0);
    80004fa6:	4681                	li	a3,0
    80004fa8:	4601                	li	a2,0
    80004faa:	4589                	li	a1,2
    80004fac:	f5040513          	addi	a0,s0,-176
    80004fb0:	aa9ff0ef          	jal	80004a58 <create>
    80004fb4:	84aa                	mv	s1,a0
    if(ip == 0){
    80004fb6:	c541                	beqz	a0,8000503e <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80004fb8:	04449703          	lh	a4,68(s1)
    80004fbc:	478d                	li	a5,3
    80004fbe:	00f71763          	bne	a4,a5,80004fcc <sys_open+0x5e>
    80004fc2:	0464d703          	lhu	a4,70(s1)
    80004fc6:	47a5                	li	a5,9
    80004fc8:	0ae7ed63          	bltu	a5,a4,80005082 <sys_open+0x114>
    80004fcc:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80004fce:	fc5fe0ef          	jal	80003f92 <filealloc>
    80004fd2:	892a                	mv	s2,a0
    80004fd4:	c179                	beqz	a0,8000509a <sys_open+0x12c>
    80004fd6:	ed4e                	sd	s3,152(sp)
    80004fd8:	a43ff0ef          	jal	80004a1a <fdalloc>
    80004fdc:	89aa                	mv	s3,a0
    80004fde:	0a054a63          	bltz	a0,80005092 <sys_open+0x124>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80004fe2:	04449703          	lh	a4,68(s1)
    80004fe6:	478d                	li	a5,3
    80004fe8:	0cf70263          	beq	a4,a5,800050ac <sys_open+0x13e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80004fec:	4789                	li	a5,2
    80004fee:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80004ff2:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80004ff6:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80004ffa:	f4c42783          	lw	a5,-180(s0)
    80004ffe:	0017c713          	xori	a4,a5,1
    80005002:	8b05                	andi	a4,a4,1
    80005004:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005008:	0037f713          	andi	a4,a5,3
    8000500c:	00e03733          	snez	a4,a4
    80005010:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80005014:	4007f793          	andi	a5,a5,1024
    80005018:	c791                	beqz	a5,80005024 <sys_open+0xb6>
    8000501a:	04449703          	lh	a4,68(s1)
    8000501e:	4789                	li	a5,2
    80005020:	08f70d63          	beq	a4,a5,800050ba <sys_open+0x14c>
    itrunc(ip);
  }

  iunlock(ip);
    80005024:	8526                	mv	a0,s1
    80005026:	aaafe0ef          	jal	800032d0 <iunlock>
  end_op();
    8000502a:	c4dfe0ef          	jal	80003c76 <end_op>

  return fd;
    8000502e:	854e                	mv	a0,s3
    80005030:	74aa                	ld	s1,168(sp)
    80005032:	790a                	ld	s2,160(sp)
    80005034:	69ea                	ld	s3,152(sp)
}
    80005036:	70ea                	ld	ra,184(sp)
    80005038:	744a                	ld	s0,176(sp)
    8000503a:	6129                	addi	sp,sp,192
    8000503c:	8082                	ret
      end_op();
    8000503e:	c39fe0ef          	jal	80003c76 <end_op>
      return -1;
    80005042:	557d                	li	a0,-1
    80005044:	74aa                	ld	s1,168(sp)
    80005046:	bfc5                	j	80005036 <sys_open+0xc8>
    if((ip = namei(path)) == 0){
    80005048:	f5040513          	addi	a0,s0,-176
    8000504c:	9edfe0ef          	jal	80003a38 <namei>
    80005050:	84aa                	mv	s1,a0
    80005052:	c11d                	beqz	a0,80005078 <sys_open+0x10a>
    ilock(ip);
    80005054:	9cefe0ef          	jal	80003222 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80005058:	04449703          	lh	a4,68(s1)
    8000505c:	4785                	li	a5,1
    8000505e:	f4f71de3          	bne	a4,a5,80004fb8 <sys_open+0x4a>
    80005062:	f4c42783          	lw	a5,-180(s0)
    80005066:	d3bd                	beqz	a5,80004fcc <sys_open+0x5e>
      iunlockput(ip);
    80005068:	8526                	mv	a0,s1
    8000506a:	bc2fe0ef          	jal	8000342c <iunlockput>
      end_op();
    8000506e:	c09fe0ef          	jal	80003c76 <end_op>
      return -1;
    80005072:	557d                	li	a0,-1
    80005074:	74aa                	ld	s1,168(sp)
    80005076:	b7c1                	j	80005036 <sys_open+0xc8>
      end_op();
    80005078:	bfffe0ef          	jal	80003c76 <end_op>
      return -1;
    8000507c:	557d                	li	a0,-1
    8000507e:	74aa                	ld	s1,168(sp)
    80005080:	bf5d                	j	80005036 <sys_open+0xc8>
    iunlockput(ip);
    80005082:	8526                	mv	a0,s1
    80005084:	ba8fe0ef          	jal	8000342c <iunlockput>
    end_op();
    80005088:	beffe0ef          	jal	80003c76 <end_op>
    return -1;
    8000508c:	557d                	li	a0,-1
    8000508e:	74aa                	ld	s1,168(sp)
    80005090:	b75d                	j	80005036 <sys_open+0xc8>
      fileclose(f);
    80005092:	854a                	mv	a0,s2
    80005094:	fa3fe0ef          	jal	80004036 <fileclose>
    80005098:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    8000509a:	8526                	mv	a0,s1
    8000509c:	b90fe0ef          	jal	8000342c <iunlockput>
    end_op();
    800050a0:	bd7fe0ef          	jal	80003c76 <end_op>
    return -1;
    800050a4:	557d                	li	a0,-1
    800050a6:	74aa                	ld	s1,168(sp)
    800050a8:	790a                	ld	s2,160(sp)
    800050aa:	b771                	j	80005036 <sys_open+0xc8>
    f->type = FD_DEVICE;
    800050ac:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    800050b0:	04649783          	lh	a5,70(s1)
    800050b4:	02f91223          	sh	a5,36(s2)
    800050b8:	bf3d                	j	80004ff6 <sys_open+0x88>
    itrunc(ip);
    800050ba:	8526                	mv	a0,s1
    800050bc:	a54fe0ef          	jal	80003310 <itrunc>
    800050c0:	b795                	j	80005024 <sys_open+0xb6>

00000000800050c2 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    800050c2:	7175                	addi	sp,sp,-144
    800050c4:	e506                	sd	ra,136(sp)
    800050c6:	e122                	sd	s0,128(sp)
    800050c8:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    800050ca:	b43fe0ef          	jal	80003c0c <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    800050ce:	08000613          	li	a2,128
    800050d2:	f7040593          	addi	a1,s0,-144
    800050d6:	4501                	li	a0,0
    800050d8:	f5cfd0ef          	jal	80002834 <argstr>
    800050dc:	02054363          	bltz	a0,80005102 <sys_mkdir+0x40>
    800050e0:	4681                	li	a3,0
    800050e2:	4601                	li	a2,0
    800050e4:	4585                	li	a1,1
    800050e6:	f7040513          	addi	a0,s0,-144
    800050ea:	96fff0ef          	jal	80004a58 <create>
    800050ee:	c911                	beqz	a0,80005102 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800050f0:	b3cfe0ef          	jal	8000342c <iunlockput>
  end_op();
    800050f4:	b83fe0ef          	jal	80003c76 <end_op>
  return 0;
    800050f8:	4501                	li	a0,0
}
    800050fa:	60aa                	ld	ra,136(sp)
    800050fc:	640a                	ld	s0,128(sp)
    800050fe:	6149                	addi	sp,sp,144
    80005100:	8082                	ret
    end_op();
    80005102:	b75fe0ef          	jal	80003c76 <end_op>
    return -1;
    80005106:	557d                	li	a0,-1
    80005108:	bfcd                	j	800050fa <sys_mkdir+0x38>

000000008000510a <sys_mknod>:

uint64
sys_mknod(void)
{
    8000510a:	7135                	addi	sp,sp,-160
    8000510c:	ed06                	sd	ra,152(sp)
    8000510e:	e922                	sd	s0,144(sp)
    80005110:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005112:	afbfe0ef          	jal	80003c0c <begin_op>
  argint(1, &major);
    80005116:	f6c40593          	addi	a1,s0,-148
    8000511a:	4505                	li	a0,1
    8000511c:	ee0fd0ef          	jal	800027fc <argint>
  argint(2, &minor);
    80005120:	f6840593          	addi	a1,s0,-152
    80005124:	4509                	li	a0,2
    80005126:	ed6fd0ef          	jal	800027fc <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    8000512a:	08000613          	li	a2,128
    8000512e:	f7040593          	addi	a1,s0,-144
    80005132:	4501                	li	a0,0
    80005134:	f00fd0ef          	jal	80002834 <argstr>
    80005138:	02054563          	bltz	a0,80005162 <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    8000513c:	f6841683          	lh	a3,-152(s0)
    80005140:	f6c41603          	lh	a2,-148(s0)
    80005144:	458d                	li	a1,3
    80005146:	f7040513          	addi	a0,s0,-144
    8000514a:	90fff0ef          	jal	80004a58 <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    8000514e:	c911                	beqz	a0,80005162 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005150:	adcfe0ef          	jal	8000342c <iunlockput>
  end_op();
    80005154:	b23fe0ef          	jal	80003c76 <end_op>
  return 0;
    80005158:	4501                	li	a0,0
}
    8000515a:	60ea                	ld	ra,152(sp)
    8000515c:	644a                	ld	s0,144(sp)
    8000515e:	610d                	addi	sp,sp,160
    80005160:	8082                	ret
    end_op();
    80005162:	b15fe0ef          	jal	80003c76 <end_op>
    return -1;
    80005166:	557d                	li	a0,-1
    80005168:	bfcd                	j	8000515a <sys_mknod+0x50>

000000008000516a <sys_chdir>:

uint64
sys_chdir(void)
{
    8000516a:	7135                	addi	sp,sp,-160
    8000516c:	ed06                	sd	ra,152(sp)
    8000516e:	e922                	sd	s0,144(sp)
    80005170:	e14a                	sd	s2,128(sp)
    80005172:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005174:	f5afc0ef          	jal	800018ce <myproc>
    80005178:	892a                	mv	s2,a0
  
  begin_op();
    8000517a:	a93fe0ef          	jal	80003c0c <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    8000517e:	08000613          	li	a2,128
    80005182:	f6040593          	addi	a1,s0,-160
    80005186:	4501                	li	a0,0
    80005188:	eacfd0ef          	jal	80002834 <argstr>
    8000518c:	04054363          	bltz	a0,800051d2 <sys_chdir+0x68>
    80005190:	e526                	sd	s1,136(sp)
    80005192:	f6040513          	addi	a0,s0,-160
    80005196:	8a3fe0ef          	jal	80003a38 <namei>
    8000519a:	84aa                	mv	s1,a0
    8000519c:	c915                	beqz	a0,800051d0 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    8000519e:	884fe0ef          	jal	80003222 <ilock>
  if(ip->type != T_DIR){
    800051a2:	04449703          	lh	a4,68(s1)
    800051a6:	4785                	li	a5,1
    800051a8:	02f71963          	bne	a4,a5,800051da <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    800051ac:	8526                	mv	a0,s1
    800051ae:	922fe0ef          	jal	800032d0 <iunlock>
  iput(p->cwd);
    800051b2:	15093503          	ld	a0,336(s2)
    800051b6:	9eefe0ef          	jal	800033a4 <iput>
  end_op();
    800051ba:	abdfe0ef          	jal	80003c76 <end_op>
  p->cwd = ip;
    800051be:	14993823          	sd	s1,336(s2)
  return 0;
    800051c2:	4501                	li	a0,0
    800051c4:	64aa                	ld	s1,136(sp)
}
    800051c6:	60ea                	ld	ra,152(sp)
    800051c8:	644a                	ld	s0,144(sp)
    800051ca:	690a                	ld	s2,128(sp)
    800051cc:	610d                	addi	sp,sp,160
    800051ce:	8082                	ret
    800051d0:	64aa                	ld	s1,136(sp)
    end_op();
    800051d2:	aa5fe0ef          	jal	80003c76 <end_op>
    return -1;
    800051d6:	557d                	li	a0,-1
    800051d8:	b7fd                	j	800051c6 <sys_chdir+0x5c>
    iunlockput(ip);
    800051da:	8526                	mv	a0,s1
    800051dc:	a50fe0ef          	jal	8000342c <iunlockput>
    end_op();
    800051e0:	a97fe0ef          	jal	80003c76 <end_op>
    return -1;
    800051e4:	557d                	li	a0,-1
    800051e6:	64aa                	ld	s1,136(sp)
    800051e8:	bff9                	j	800051c6 <sys_chdir+0x5c>

00000000800051ea <sys_exec>:

uint64
sys_exec(void)
{
    800051ea:	7121                	addi	sp,sp,-448
    800051ec:	ff06                	sd	ra,440(sp)
    800051ee:	fb22                	sd	s0,432(sp)
    800051f0:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    800051f2:	e4840593          	addi	a1,s0,-440
    800051f6:	4505                	li	a0,1
    800051f8:	e20fd0ef          	jal	80002818 <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    800051fc:	08000613          	li	a2,128
    80005200:	f5040593          	addi	a1,s0,-176
    80005204:	4501                	li	a0,0
    80005206:	e2efd0ef          	jal	80002834 <argstr>
    8000520a:	87aa                	mv	a5,a0
    return -1;
    8000520c:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    8000520e:	0c07c463          	bltz	a5,800052d6 <sys_exec+0xec>
    80005212:	f726                	sd	s1,424(sp)
    80005214:	f34a                	sd	s2,416(sp)
    80005216:	ef4e                	sd	s3,408(sp)
    80005218:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    8000521a:	10000613          	li	a2,256
    8000521e:	4581                	li	a1,0
    80005220:	e5040513          	addi	a0,s0,-432
    80005224:	a7ffb0ef          	jal	80000ca2 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80005228:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    8000522c:	89a6                	mv	s3,s1
    8000522e:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    80005230:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80005234:	00391513          	slli	a0,s2,0x3
    80005238:	e4040593          	addi	a1,s0,-448
    8000523c:	e4843783          	ld	a5,-440(s0)
    80005240:	953e                	add	a0,a0,a5
    80005242:	d30fd0ef          	jal	80002772 <fetchaddr>
    80005246:	02054663          	bltz	a0,80005272 <sys_exec+0x88>
      goto bad;
    }
    if(uarg == 0){
    8000524a:	e4043783          	ld	a5,-448(s0)
    8000524e:	c3a9                	beqz	a5,80005290 <sys_exec+0xa6>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80005250:	8affb0ef          	jal	80000afe <kalloc>
    80005254:	85aa                	mv	a1,a0
    80005256:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    8000525a:	cd01                	beqz	a0,80005272 <sys_exec+0x88>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    8000525c:	6605                	lui	a2,0x1
    8000525e:	e4043503          	ld	a0,-448(s0)
    80005262:	d5afd0ef          	jal	800027bc <fetchstr>
    80005266:	00054663          	bltz	a0,80005272 <sys_exec+0x88>
    if(i >= NELEM(argv)){
    8000526a:	0905                	addi	s2,s2,1
    8000526c:	09a1                	addi	s3,s3,8
    8000526e:	fd4913e3          	bne	s2,s4,80005234 <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005272:	f5040913          	addi	s2,s0,-176
    80005276:	6088                	ld	a0,0(s1)
    80005278:	c931                	beqz	a0,800052cc <sys_exec+0xe2>
    kfree(argv[i]);
    8000527a:	fa2fb0ef          	jal	80000a1c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000527e:	04a1                	addi	s1,s1,8
    80005280:	ff249be3          	bne	s1,s2,80005276 <sys_exec+0x8c>
  return -1;
    80005284:	557d                	li	a0,-1
    80005286:	74ba                	ld	s1,424(sp)
    80005288:	791a                	ld	s2,416(sp)
    8000528a:	69fa                	ld	s3,408(sp)
    8000528c:	6a5a                	ld	s4,400(sp)
    8000528e:	a0a1                	j	800052d6 <sys_exec+0xec>
      argv[i] = 0;
    80005290:	0009079b          	sext.w	a5,s2
    80005294:	078e                	slli	a5,a5,0x3
    80005296:	fd078793          	addi	a5,a5,-48
    8000529a:	97a2                	add	a5,a5,s0
    8000529c:	e807b023          	sd	zero,-384(a5)
  int ret = kexec(path, argv);
    800052a0:	e5040593          	addi	a1,s0,-432
    800052a4:	f5040513          	addi	a0,s0,-176
    800052a8:	ba8ff0ef          	jal	80004650 <kexec>
    800052ac:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800052ae:	f5040993          	addi	s3,s0,-176
    800052b2:	6088                	ld	a0,0(s1)
    800052b4:	c511                	beqz	a0,800052c0 <sys_exec+0xd6>
    kfree(argv[i]);
    800052b6:	f66fb0ef          	jal	80000a1c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800052ba:	04a1                	addi	s1,s1,8
    800052bc:	ff349be3          	bne	s1,s3,800052b2 <sys_exec+0xc8>
  return ret;
    800052c0:	854a                	mv	a0,s2
    800052c2:	74ba                	ld	s1,424(sp)
    800052c4:	791a                	ld	s2,416(sp)
    800052c6:	69fa                	ld	s3,408(sp)
    800052c8:	6a5a                	ld	s4,400(sp)
    800052ca:	a031                	j	800052d6 <sys_exec+0xec>
  return -1;
    800052cc:	557d                	li	a0,-1
    800052ce:	74ba                	ld	s1,424(sp)
    800052d0:	791a                	ld	s2,416(sp)
    800052d2:	69fa                	ld	s3,408(sp)
    800052d4:	6a5a                	ld	s4,400(sp)
}
    800052d6:	70fa                	ld	ra,440(sp)
    800052d8:	745a                	ld	s0,432(sp)
    800052da:	6139                	addi	sp,sp,448
    800052dc:	8082                	ret

00000000800052de <sys_pipe>:

uint64
sys_pipe(void)
{
    800052de:	7139                	addi	sp,sp,-64
    800052e0:	fc06                	sd	ra,56(sp)
    800052e2:	f822                	sd	s0,48(sp)
    800052e4:	f426                	sd	s1,40(sp)
    800052e6:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    800052e8:	de6fc0ef          	jal	800018ce <myproc>
    800052ec:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    800052ee:	fd840593          	addi	a1,s0,-40
    800052f2:	4501                	li	a0,0
    800052f4:	d24fd0ef          	jal	80002818 <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    800052f8:	fc840593          	addi	a1,s0,-56
    800052fc:	fd040513          	addi	a0,s0,-48
    80005300:	85cff0ef          	jal	8000435c <pipealloc>
    return -1;
    80005304:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80005306:	0a054463          	bltz	a0,800053ae <sys_pipe+0xd0>
  fd0 = -1;
    8000530a:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    8000530e:	fd043503          	ld	a0,-48(s0)
    80005312:	f08ff0ef          	jal	80004a1a <fdalloc>
    80005316:	fca42223          	sw	a0,-60(s0)
    8000531a:	08054163          	bltz	a0,8000539c <sys_pipe+0xbe>
    8000531e:	fc843503          	ld	a0,-56(s0)
    80005322:	ef8ff0ef          	jal	80004a1a <fdalloc>
    80005326:	fca42023          	sw	a0,-64(s0)
    8000532a:	06054063          	bltz	a0,8000538a <sys_pipe+0xac>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    8000532e:	4691                	li	a3,4
    80005330:	fc440613          	addi	a2,s0,-60
    80005334:	fd843583          	ld	a1,-40(s0)
    80005338:	68a8                	ld	a0,80(s1)
    8000533a:	aa8fc0ef          	jal	800015e2 <copyout>
    8000533e:	00054e63          	bltz	a0,8000535a <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    80005342:	4691                	li	a3,4
    80005344:	fc040613          	addi	a2,s0,-64
    80005348:	fd843583          	ld	a1,-40(s0)
    8000534c:	0591                	addi	a1,a1,4
    8000534e:	68a8                	ld	a0,80(s1)
    80005350:	a92fc0ef          	jal	800015e2 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005354:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005356:	04055c63          	bgez	a0,800053ae <sys_pipe+0xd0>
    p->ofile[fd0] = 0;
    8000535a:	fc442783          	lw	a5,-60(s0)
    8000535e:	07e9                	addi	a5,a5,26
    80005360:	078e                	slli	a5,a5,0x3
    80005362:	97a6                	add	a5,a5,s1
    80005364:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005368:	fc042783          	lw	a5,-64(s0)
    8000536c:	07e9                	addi	a5,a5,26
    8000536e:	078e                	slli	a5,a5,0x3
    80005370:	94be                	add	s1,s1,a5
    80005372:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005376:	fd043503          	ld	a0,-48(s0)
    8000537a:	cbdfe0ef          	jal	80004036 <fileclose>
    fileclose(wf);
    8000537e:	fc843503          	ld	a0,-56(s0)
    80005382:	cb5fe0ef          	jal	80004036 <fileclose>
    return -1;
    80005386:	57fd                	li	a5,-1
    80005388:	a01d                	j	800053ae <sys_pipe+0xd0>
    if(fd0 >= 0)
    8000538a:	fc442783          	lw	a5,-60(s0)
    8000538e:	0007c763          	bltz	a5,8000539c <sys_pipe+0xbe>
      p->ofile[fd0] = 0;
    80005392:	07e9                	addi	a5,a5,26
    80005394:	078e                	slli	a5,a5,0x3
    80005396:	97a6                	add	a5,a5,s1
    80005398:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    8000539c:	fd043503          	ld	a0,-48(s0)
    800053a0:	c97fe0ef          	jal	80004036 <fileclose>
    fileclose(wf);
    800053a4:	fc843503          	ld	a0,-56(s0)
    800053a8:	c8ffe0ef          	jal	80004036 <fileclose>
    return -1;
    800053ac:	57fd                	li	a5,-1
}
    800053ae:	853e                	mv	a0,a5
    800053b0:	70e2                	ld	ra,56(sp)
    800053b2:	7442                	ld	s0,48(sp)
    800053b4:	74a2                	ld	s1,40(sp)
    800053b6:	6121                	addi	sp,sp,64
    800053b8:	8082                	ret
    800053ba:	0000                	unimp
    800053bc:	0000                	unimp
	...

00000000800053c0 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    800053c0:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    800053c2:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    800053c4:	e80e                	sd	gp,16(sp)
        sd tp, 24(sp)
    800053c6:	ec12                	sd	tp,24(sp)
        sd t0, 32(sp)
    800053c8:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    800053ca:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    800053cc:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    800053ce:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    800053d0:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    800053d2:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    800053d4:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    800053d6:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    800053d8:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    800053da:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    800053dc:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    800053de:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    800053e0:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    800053e2:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    800053e4:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    800053e6:	a9cfd0ef          	jal	80002682 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    800053ea:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    800053ec:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    800053ee:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    800053f0:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    800053f2:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    800053f4:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    800053f6:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    800053f8:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    800053fa:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    800053fc:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    800053fe:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80005400:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005402:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005404:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005406:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005408:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    8000540a:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    8000540c:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    8000540e:	10200073          	sret
	...

000000008000541e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    8000541e:	1141                	addi	sp,sp,-16
    80005420:	e422                	sd	s0,8(sp)
    80005422:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80005424:	0c0007b7          	lui	a5,0xc000
    80005428:	4705                	li	a4,1
    8000542a:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    8000542c:	0c0007b7          	lui	a5,0xc000
    80005430:	c3d8                	sw	a4,4(a5)
}
    80005432:	6422                	ld	s0,8(sp)
    80005434:	0141                	addi	sp,sp,16
    80005436:	8082                	ret

0000000080005438 <plicinithart>:

void
plicinithart(void)
{
    80005438:	1141                	addi	sp,sp,-16
    8000543a:	e406                	sd	ra,8(sp)
    8000543c:	e022                	sd	s0,0(sp)
    8000543e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005440:	c62fc0ef          	jal	800018a2 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80005444:	0085171b          	slliw	a4,a0,0x8
    80005448:	0c0027b7          	lui	a5,0xc002
    8000544c:	97ba                	add	a5,a5,a4
    8000544e:	40200713          	li	a4,1026
    80005452:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80005456:	00d5151b          	slliw	a0,a0,0xd
    8000545a:	0c2017b7          	lui	a5,0xc201
    8000545e:	97aa                	add	a5,a5,a0
    80005460:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    80005464:	60a2                	ld	ra,8(sp)
    80005466:	6402                	ld	s0,0(sp)
    80005468:	0141                	addi	sp,sp,16
    8000546a:	8082                	ret

000000008000546c <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    8000546c:	1141                	addi	sp,sp,-16
    8000546e:	e406                	sd	ra,8(sp)
    80005470:	e022                	sd	s0,0(sp)
    80005472:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005474:	c2efc0ef          	jal	800018a2 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80005478:	00d5151b          	slliw	a0,a0,0xd
    8000547c:	0c2017b7          	lui	a5,0xc201
    80005480:	97aa                	add	a5,a5,a0
  return irq;
}
    80005482:	43c8                	lw	a0,4(a5)
    80005484:	60a2                	ld	ra,8(sp)
    80005486:	6402                	ld	s0,0(sp)
    80005488:	0141                	addi	sp,sp,16
    8000548a:	8082                	ret

000000008000548c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    8000548c:	1101                	addi	sp,sp,-32
    8000548e:	ec06                	sd	ra,24(sp)
    80005490:	e822                	sd	s0,16(sp)
    80005492:	e426                	sd	s1,8(sp)
    80005494:	1000                	addi	s0,sp,32
    80005496:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005498:	c0afc0ef          	jal	800018a2 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    8000549c:	00d5151b          	slliw	a0,a0,0xd
    800054a0:	0c2017b7          	lui	a5,0xc201
    800054a4:	97aa                	add	a5,a5,a0
    800054a6:	c3c4                	sw	s1,4(a5)
}
    800054a8:	60e2                	ld	ra,24(sp)
    800054aa:	6442                	ld	s0,16(sp)
    800054ac:	64a2                	ld	s1,8(sp)
    800054ae:	6105                	addi	sp,sp,32
    800054b0:	8082                	ret

00000000800054b2 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    800054b2:	1141                	addi	sp,sp,-16
    800054b4:	e406                	sd	ra,8(sp)
    800054b6:	e022                	sd	s0,0(sp)
    800054b8:	0800                	addi	s0,sp,16
  if(i >= NUM)
    800054ba:	479d                	li	a5,7
    800054bc:	04a7ca63          	blt	a5,a0,80005510 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    800054c0:	0001e797          	auipc	a5,0x1e
    800054c4:	13878793          	addi	a5,a5,312 # 800235f8 <disk>
    800054c8:	97aa                	add	a5,a5,a0
    800054ca:	0187c783          	lbu	a5,24(a5)
    800054ce:	e7b9                	bnez	a5,8000551c <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    800054d0:	00451693          	slli	a3,a0,0x4
    800054d4:	0001e797          	auipc	a5,0x1e
    800054d8:	12478793          	addi	a5,a5,292 # 800235f8 <disk>
    800054dc:	6398                	ld	a4,0(a5)
    800054de:	9736                	add	a4,a4,a3
    800054e0:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    800054e4:	6398                	ld	a4,0(a5)
    800054e6:	9736                	add	a4,a4,a3
    800054e8:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    800054ec:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    800054f0:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    800054f4:	97aa                	add	a5,a5,a0
    800054f6:	4705                	li	a4,1
    800054f8:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    800054fc:	0001e517          	auipc	a0,0x1e
    80005500:	11450513          	addi	a0,a0,276 # 80023610 <disk+0x18>
    80005504:	a33fc0ef          	jal	80001f36 <wakeup>
}
    80005508:	60a2                	ld	ra,8(sp)
    8000550a:	6402                	ld	s0,0(sp)
    8000550c:	0141                	addi	sp,sp,16
    8000550e:	8082                	ret
    panic("free_desc 1");
    80005510:	00002517          	auipc	a0,0x2
    80005514:	14050513          	addi	a0,a0,320 # 80007650 <etext+0x650>
    80005518:	ac8fb0ef          	jal	800007e0 <panic>
    panic("free_desc 2");
    8000551c:	00002517          	auipc	a0,0x2
    80005520:	14450513          	addi	a0,a0,324 # 80007660 <etext+0x660>
    80005524:	abcfb0ef          	jal	800007e0 <panic>

0000000080005528 <virtio_disk_init>:
{
    80005528:	1101                	addi	sp,sp,-32
    8000552a:	ec06                	sd	ra,24(sp)
    8000552c:	e822                	sd	s0,16(sp)
    8000552e:	e426                	sd	s1,8(sp)
    80005530:	e04a                	sd	s2,0(sp)
    80005532:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005534:	00002597          	auipc	a1,0x2
    80005538:	13c58593          	addi	a1,a1,316 # 80007670 <etext+0x670>
    8000553c:	0001e517          	auipc	a0,0x1e
    80005540:	1e450513          	addi	a0,a0,484 # 80023720 <disk+0x128>
    80005544:	e0afb0ef          	jal	80000b4e <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005548:	100017b7          	lui	a5,0x10001
    8000554c:	4398                	lw	a4,0(a5)
    8000554e:	2701                	sext.w	a4,a4
    80005550:	747277b7          	lui	a5,0x74727
    80005554:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005558:	18f71063          	bne	a4,a5,800056d8 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    8000555c:	100017b7          	lui	a5,0x10001
    80005560:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    80005562:	439c                	lw	a5,0(a5)
    80005564:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005566:	4709                	li	a4,2
    80005568:	16e79863          	bne	a5,a4,800056d8 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000556c:	100017b7          	lui	a5,0x10001
    80005570:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    80005572:	439c                	lw	a5,0(a5)
    80005574:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80005576:	16e79163          	bne	a5,a4,800056d8 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    8000557a:	100017b7          	lui	a5,0x10001
    8000557e:	47d8                	lw	a4,12(a5)
    80005580:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005582:	554d47b7          	lui	a5,0x554d4
    80005586:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    8000558a:	14f71763          	bne	a4,a5,800056d8 <virtio_disk_init+0x1b0>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000558e:	100017b7          	lui	a5,0x10001
    80005592:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005596:	4705                	li	a4,1
    80005598:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000559a:	470d                	li	a4,3
    8000559c:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    8000559e:	10001737          	lui	a4,0x10001
    800055a2:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    800055a4:	c7ffe737          	lui	a4,0xc7ffe
    800055a8:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47fdb027>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    800055ac:	8ef9                	and	a3,a3,a4
    800055ae:	10001737          	lui	a4,0x10001
    800055b2:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    800055b4:	472d                	li	a4,11
    800055b6:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800055b8:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    800055bc:	439c                	lw	a5,0(a5)
    800055be:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    800055c2:	8ba1                	andi	a5,a5,8
    800055c4:	12078063          	beqz	a5,800056e4 <virtio_disk_init+0x1bc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    800055c8:	100017b7          	lui	a5,0x10001
    800055cc:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    800055d0:	100017b7          	lui	a5,0x10001
    800055d4:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    800055d8:	439c                	lw	a5,0(a5)
    800055da:	2781                	sext.w	a5,a5
    800055dc:	10079a63          	bnez	a5,800056f0 <virtio_disk_init+0x1c8>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    800055e0:	100017b7          	lui	a5,0x10001
    800055e4:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    800055e8:	439c                	lw	a5,0(a5)
    800055ea:	2781                	sext.w	a5,a5
  if(max == 0)
    800055ec:	10078863          	beqz	a5,800056fc <virtio_disk_init+0x1d4>
  if(max < NUM)
    800055f0:	471d                	li	a4,7
    800055f2:	10f77b63          	bgeu	a4,a5,80005708 <virtio_disk_init+0x1e0>
  disk.desc = kalloc();
    800055f6:	d08fb0ef          	jal	80000afe <kalloc>
    800055fa:	0001e497          	auipc	s1,0x1e
    800055fe:	ffe48493          	addi	s1,s1,-2 # 800235f8 <disk>
    80005602:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005604:	cfafb0ef          	jal	80000afe <kalloc>
    80005608:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    8000560a:	cf4fb0ef          	jal	80000afe <kalloc>
    8000560e:	87aa                	mv	a5,a0
    80005610:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    80005612:	6088                	ld	a0,0(s1)
    80005614:	10050063          	beqz	a0,80005714 <virtio_disk_init+0x1ec>
    80005618:	0001e717          	auipc	a4,0x1e
    8000561c:	fe873703          	ld	a4,-24(a4) # 80023600 <disk+0x8>
    80005620:	0e070a63          	beqz	a4,80005714 <virtio_disk_init+0x1ec>
    80005624:	0e078863          	beqz	a5,80005714 <virtio_disk_init+0x1ec>
  memset(disk.desc, 0, PGSIZE);
    80005628:	6605                	lui	a2,0x1
    8000562a:	4581                	li	a1,0
    8000562c:	e76fb0ef          	jal	80000ca2 <memset>
  memset(disk.avail, 0, PGSIZE);
    80005630:	0001e497          	auipc	s1,0x1e
    80005634:	fc848493          	addi	s1,s1,-56 # 800235f8 <disk>
    80005638:	6605                	lui	a2,0x1
    8000563a:	4581                	li	a1,0
    8000563c:	6488                	ld	a0,8(s1)
    8000563e:	e64fb0ef          	jal	80000ca2 <memset>
  memset(disk.used, 0, PGSIZE);
    80005642:	6605                	lui	a2,0x1
    80005644:	4581                	li	a1,0
    80005646:	6888                	ld	a0,16(s1)
    80005648:	e5afb0ef          	jal	80000ca2 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    8000564c:	100017b7          	lui	a5,0x10001
    80005650:	4721                	li	a4,8
    80005652:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005654:	4098                	lw	a4,0(s1)
    80005656:	100017b7          	lui	a5,0x10001
    8000565a:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    8000565e:	40d8                	lw	a4,4(s1)
    80005660:	100017b7          	lui	a5,0x10001
    80005664:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005668:	649c                	ld	a5,8(s1)
    8000566a:	0007869b          	sext.w	a3,a5
    8000566e:	10001737          	lui	a4,0x10001
    80005672:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005676:	9781                	srai	a5,a5,0x20
    80005678:	10001737          	lui	a4,0x10001
    8000567c:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005680:	689c                	ld	a5,16(s1)
    80005682:	0007869b          	sext.w	a3,a5
    80005686:	10001737          	lui	a4,0x10001
    8000568a:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    8000568e:	9781                	srai	a5,a5,0x20
    80005690:	10001737          	lui	a4,0x10001
    80005694:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005698:	10001737          	lui	a4,0x10001
    8000569c:	4785                	li	a5,1
    8000569e:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    800056a0:	00f48c23          	sb	a5,24(s1)
    800056a4:	00f48ca3          	sb	a5,25(s1)
    800056a8:	00f48d23          	sb	a5,26(s1)
    800056ac:	00f48da3          	sb	a5,27(s1)
    800056b0:	00f48e23          	sb	a5,28(s1)
    800056b4:	00f48ea3          	sb	a5,29(s1)
    800056b8:	00f48f23          	sb	a5,30(s1)
    800056bc:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    800056c0:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    800056c4:	100017b7          	lui	a5,0x10001
    800056c8:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    800056cc:	60e2                	ld	ra,24(sp)
    800056ce:	6442                	ld	s0,16(sp)
    800056d0:	64a2                	ld	s1,8(sp)
    800056d2:	6902                	ld	s2,0(sp)
    800056d4:	6105                	addi	sp,sp,32
    800056d6:	8082                	ret
    panic("could not find virtio disk");
    800056d8:	00002517          	auipc	a0,0x2
    800056dc:	fa850513          	addi	a0,a0,-88 # 80007680 <etext+0x680>
    800056e0:	900fb0ef          	jal	800007e0 <panic>
    panic("virtio disk FEATURES_OK unset");
    800056e4:	00002517          	auipc	a0,0x2
    800056e8:	fbc50513          	addi	a0,a0,-68 # 800076a0 <etext+0x6a0>
    800056ec:	8f4fb0ef          	jal	800007e0 <panic>
    panic("virtio disk should not be ready");
    800056f0:	00002517          	auipc	a0,0x2
    800056f4:	fd050513          	addi	a0,a0,-48 # 800076c0 <etext+0x6c0>
    800056f8:	8e8fb0ef          	jal	800007e0 <panic>
    panic("virtio disk has no queue 0");
    800056fc:	00002517          	auipc	a0,0x2
    80005700:	fe450513          	addi	a0,a0,-28 # 800076e0 <etext+0x6e0>
    80005704:	8dcfb0ef          	jal	800007e0 <panic>
    panic("virtio disk max queue too short");
    80005708:	00002517          	auipc	a0,0x2
    8000570c:	ff850513          	addi	a0,a0,-8 # 80007700 <etext+0x700>
    80005710:	8d0fb0ef          	jal	800007e0 <panic>
    panic("virtio disk kalloc");
    80005714:	00002517          	auipc	a0,0x2
    80005718:	00c50513          	addi	a0,a0,12 # 80007720 <etext+0x720>
    8000571c:	8c4fb0ef          	jal	800007e0 <panic>

0000000080005720 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005720:	7159                	addi	sp,sp,-112
    80005722:	f486                	sd	ra,104(sp)
    80005724:	f0a2                	sd	s0,96(sp)
    80005726:	eca6                	sd	s1,88(sp)
    80005728:	e8ca                	sd	s2,80(sp)
    8000572a:	e4ce                	sd	s3,72(sp)
    8000572c:	e0d2                	sd	s4,64(sp)
    8000572e:	fc56                	sd	s5,56(sp)
    80005730:	f85a                	sd	s6,48(sp)
    80005732:	f45e                	sd	s7,40(sp)
    80005734:	f062                	sd	s8,32(sp)
    80005736:	ec66                	sd	s9,24(sp)
    80005738:	1880                	addi	s0,sp,112
    8000573a:	8a2a                	mv	s4,a0
    8000573c:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    8000573e:	00c52c83          	lw	s9,12(a0)
    80005742:	001c9c9b          	slliw	s9,s9,0x1
    80005746:	1c82                	slli	s9,s9,0x20
    80005748:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    8000574c:	0001e517          	auipc	a0,0x1e
    80005750:	fd450513          	addi	a0,a0,-44 # 80023720 <disk+0x128>
    80005754:	c7afb0ef          	jal	80000bce <acquire>
  for(int i = 0; i < 3; i++){
    80005758:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    8000575a:	44a1                	li	s1,8
      disk.free[i] = 0;
    8000575c:	0001eb17          	auipc	s6,0x1e
    80005760:	e9cb0b13          	addi	s6,s6,-356 # 800235f8 <disk>
  for(int i = 0; i < 3; i++){
    80005764:	4a8d                	li	s5,3
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80005766:	0001ec17          	auipc	s8,0x1e
    8000576a:	fbac0c13          	addi	s8,s8,-70 # 80023720 <disk+0x128>
    8000576e:	a8b9                	j	800057cc <virtio_disk_rw+0xac>
      disk.free[i] = 0;
    80005770:	00fb0733          	add	a4,s6,a5
    80005774:	00070c23          	sb	zero,24(a4) # 10001018 <_entry-0x6fffefe8>
    idx[i] = alloc_desc();
    80005778:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    8000577a:	0207c563          	bltz	a5,800057a4 <virtio_disk_rw+0x84>
  for(int i = 0; i < 3; i++){
    8000577e:	2905                	addiw	s2,s2,1
    80005780:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005782:	05590963          	beq	s2,s5,800057d4 <virtio_disk_rw+0xb4>
    idx[i] = alloc_desc();
    80005786:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    80005788:	0001e717          	auipc	a4,0x1e
    8000578c:	e7070713          	addi	a4,a4,-400 # 800235f8 <disk>
    80005790:	87ce                	mv	a5,s3
    if(disk.free[i]){
    80005792:	01874683          	lbu	a3,24(a4)
    80005796:	fee9                	bnez	a3,80005770 <virtio_disk_rw+0x50>
  for(int i = 0; i < NUM; i++){
    80005798:	2785                	addiw	a5,a5,1
    8000579a:	0705                	addi	a4,a4,1
    8000579c:	fe979be3          	bne	a5,s1,80005792 <virtio_disk_rw+0x72>
    idx[i] = alloc_desc();
    800057a0:	57fd                	li	a5,-1
    800057a2:	c19c                	sw	a5,0(a1)
      for(int j = 0; j < i; j++)
    800057a4:	01205d63          	blez	s2,800057be <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    800057a8:	f9042503          	lw	a0,-112(s0)
    800057ac:	d07ff0ef          	jal	800054b2 <free_desc>
      for(int j = 0; j < i; j++)
    800057b0:	4785                	li	a5,1
    800057b2:	0127d663          	bge	a5,s2,800057be <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    800057b6:	f9442503          	lw	a0,-108(s0)
    800057ba:	cf9ff0ef          	jal	800054b2 <free_desc>
    sleep(&disk.free[0], &disk.vdisk_lock);
    800057be:	85e2                	mv	a1,s8
    800057c0:	0001e517          	auipc	a0,0x1e
    800057c4:	e5050513          	addi	a0,a0,-432 # 80023610 <disk+0x18>
    800057c8:	f22fc0ef          	jal	80001eea <sleep>
  for(int i = 0; i < 3; i++){
    800057cc:	f9040613          	addi	a2,s0,-112
    800057d0:	894e                	mv	s2,s3
    800057d2:	bf55                	j	80005786 <virtio_disk_rw+0x66>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800057d4:	f9042503          	lw	a0,-112(s0)
    800057d8:	00451693          	slli	a3,a0,0x4

  if(write)
    800057dc:	0001e797          	auipc	a5,0x1e
    800057e0:	e1c78793          	addi	a5,a5,-484 # 800235f8 <disk>
    800057e4:	00a50713          	addi	a4,a0,10
    800057e8:	0712                	slli	a4,a4,0x4
    800057ea:	973e                	add	a4,a4,a5
    800057ec:	01703633          	snez	a2,s7
    800057f0:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    800057f2:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    800057f6:	01973823          	sd	s9,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    800057fa:	6398                	ld	a4,0(a5)
    800057fc:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800057fe:	0a868613          	addi	a2,a3,168
    80005802:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    80005804:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005806:	6390                	ld	a2,0(a5)
    80005808:	00d605b3          	add	a1,a2,a3
    8000580c:	4741                	li	a4,16
    8000580e:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005810:	4805                	li	a6,1
    80005812:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    80005816:	f9442703          	lw	a4,-108(s0)
    8000581a:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64) b->data;
    8000581e:	0712                	slli	a4,a4,0x4
    80005820:	963a                	add	a2,a2,a4
    80005822:	058a0593          	addi	a1,s4,88
    80005826:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80005828:	0007b883          	ld	a7,0(a5)
    8000582c:	9746                	add	a4,a4,a7
    8000582e:	40000613          	li	a2,1024
    80005832:	c710                	sw	a2,8(a4)
  if(write)
    80005834:	001bb613          	seqz	a2,s7
    80005838:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    8000583c:	00166613          	ori	a2,a2,1
    80005840:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005844:	f9842583          	lw	a1,-104(s0)
    80005848:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    8000584c:	00250613          	addi	a2,a0,2
    80005850:	0612                	slli	a2,a2,0x4
    80005852:	963e                	add	a2,a2,a5
    80005854:	577d                	li	a4,-1
    80005856:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    8000585a:	0592                	slli	a1,a1,0x4
    8000585c:	98ae                	add	a7,a7,a1
    8000585e:	03068713          	addi	a4,a3,48
    80005862:	973e                	add	a4,a4,a5
    80005864:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005868:	6398                	ld	a4,0(a5)
    8000586a:	972e                	add	a4,a4,a1
    8000586c:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005870:	4689                	li	a3,2
    80005872:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005876:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    8000587a:	010a2223          	sw	a6,4(s4)
  disk.info[idx[0]].b = b;
    8000587e:	01463423          	sd	s4,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005882:	6794                	ld	a3,8(a5)
    80005884:	0026d703          	lhu	a4,2(a3)
    80005888:	8b1d                	andi	a4,a4,7
    8000588a:	0706                	slli	a4,a4,0x1
    8000588c:	96ba                	add	a3,a3,a4
    8000588e:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80005892:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005896:	6798                	ld	a4,8(a5)
    80005898:	00275783          	lhu	a5,2(a4)
    8000589c:	2785                	addiw	a5,a5,1
    8000589e:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    800058a2:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    800058a6:	100017b7          	lui	a5,0x10001
    800058aa:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    800058ae:	004a2783          	lw	a5,4(s4)
    sleep(b, &disk.vdisk_lock);
    800058b2:	0001e917          	auipc	s2,0x1e
    800058b6:	e6e90913          	addi	s2,s2,-402 # 80023720 <disk+0x128>
  while(b->disk == 1) {
    800058ba:	4485                	li	s1,1
    800058bc:	01079a63          	bne	a5,a6,800058d0 <virtio_disk_rw+0x1b0>
    sleep(b, &disk.vdisk_lock);
    800058c0:	85ca                	mv	a1,s2
    800058c2:	8552                	mv	a0,s4
    800058c4:	e26fc0ef          	jal	80001eea <sleep>
  while(b->disk == 1) {
    800058c8:	004a2783          	lw	a5,4(s4)
    800058cc:	fe978ae3          	beq	a5,s1,800058c0 <virtio_disk_rw+0x1a0>
  }

  disk.info[idx[0]].b = 0;
    800058d0:	f9042903          	lw	s2,-112(s0)
    800058d4:	00290713          	addi	a4,s2,2
    800058d8:	0712                	slli	a4,a4,0x4
    800058da:	0001e797          	auipc	a5,0x1e
    800058de:	d1e78793          	addi	a5,a5,-738 # 800235f8 <disk>
    800058e2:	97ba                	add	a5,a5,a4
    800058e4:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    800058e8:	0001e997          	auipc	s3,0x1e
    800058ec:	d1098993          	addi	s3,s3,-752 # 800235f8 <disk>
    800058f0:	00491713          	slli	a4,s2,0x4
    800058f4:	0009b783          	ld	a5,0(s3)
    800058f8:	97ba                	add	a5,a5,a4
    800058fa:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    800058fe:	854a                	mv	a0,s2
    80005900:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005904:	bafff0ef          	jal	800054b2 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80005908:	8885                	andi	s1,s1,1
    8000590a:	f0fd                	bnez	s1,800058f0 <virtio_disk_rw+0x1d0>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    8000590c:	0001e517          	auipc	a0,0x1e
    80005910:	e1450513          	addi	a0,a0,-492 # 80023720 <disk+0x128>
    80005914:	b52fb0ef          	jal	80000c66 <release>
}
    80005918:	70a6                	ld	ra,104(sp)
    8000591a:	7406                	ld	s0,96(sp)
    8000591c:	64e6                	ld	s1,88(sp)
    8000591e:	6946                	ld	s2,80(sp)
    80005920:	69a6                	ld	s3,72(sp)
    80005922:	6a06                	ld	s4,64(sp)
    80005924:	7ae2                	ld	s5,56(sp)
    80005926:	7b42                	ld	s6,48(sp)
    80005928:	7ba2                	ld	s7,40(sp)
    8000592a:	7c02                	ld	s8,32(sp)
    8000592c:	6ce2                	ld	s9,24(sp)
    8000592e:	6165                	addi	sp,sp,112
    80005930:	8082                	ret

0000000080005932 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005932:	1101                	addi	sp,sp,-32
    80005934:	ec06                	sd	ra,24(sp)
    80005936:	e822                	sd	s0,16(sp)
    80005938:	e426                	sd	s1,8(sp)
    8000593a:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    8000593c:	0001e497          	auipc	s1,0x1e
    80005940:	cbc48493          	addi	s1,s1,-836 # 800235f8 <disk>
    80005944:	0001e517          	auipc	a0,0x1e
    80005948:	ddc50513          	addi	a0,a0,-548 # 80023720 <disk+0x128>
    8000594c:	a82fb0ef          	jal	80000bce <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005950:	100017b7          	lui	a5,0x10001
    80005954:	53b8                	lw	a4,96(a5)
    80005956:	8b0d                	andi	a4,a4,3
    80005958:	100017b7          	lui	a5,0x10001
    8000595c:	d3f8                	sw	a4,100(a5)

  __sync_synchronize();
    8000595e:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80005962:	689c                	ld	a5,16(s1)
    80005964:	0204d703          	lhu	a4,32(s1)
    80005968:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    8000596c:	04f70663          	beq	a4,a5,800059b8 <virtio_disk_intr+0x86>
    __sync_synchronize();
    80005970:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005974:	6898                	ld	a4,16(s1)
    80005976:	0204d783          	lhu	a5,32(s1)
    8000597a:	8b9d                	andi	a5,a5,7
    8000597c:	078e                	slli	a5,a5,0x3
    8000597e:	97ba                	add	a5,a5,a4
    80005980:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80005982:	00278713          	addi	a4,a5,2
    80005986:	0712                	slli	a4,a4,0x4
    80005988:	9726                	add	a4,a4,s1
    8000598a:	01074703          	lbu	a4,16(a4)
    8000598e:	e321                	bnez	a4,800059ce <virtio_disk_intr+0x9c>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005990:	0789                	addi	a5,a5,2
    80005992:	0792                	slli	a5,a5,0x4
    80005994:	97a6                	add	a5,a5,s1
    80005996:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80005998:	00052223          	sw	zero,4(a0)
    wakeup(b);
    8000599c:	d9afc0ef          	jal	80001f36 <wakeup>

    disk.used_idx += 1;
    800059a0:	0204d783          	lhu	a5,32(s1)
    800059a4:	2785                	addiw	a5,a5,1
    800059a6:	17c2                	slli	a5,a5,0x30
    800059a8:	93c1                	srli	a5,a5,0x30
    800059aa:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    800059ae:	6898                	ld	a4,16(s1)
    800059b0:	00275703          	lhu	a4,2(a4)
    800059b4:	faf71ee3          	bne	a4,a5,80005970 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    800059b8:	0001e517          	auipc	a0,0x1e
    800059bc:	d6850513          	addi	a0,a0,-664 # 80023720 <disk+0x128>
    800059c0:	aa6fb0ef          	jal	80000c66 <release>
}
    800059c4:	60e2                	ld	ra,24(sp)
    800059c6:	6442                	ld	s0,16(sp)
    800059c8:	64a2                	ld	s1,8(sp)
    800059ca:	6105                	addi	sp,sp,32
    800059cc:	8082                	ret
      panic("virtio_disk_intr status");
    800059ce:	00002517          	auipc	a0,0x2
    800059d2:	d6a50513          	addi	a0,a0,-662 # 80007738 <etext+0x738>
    800059d6:	e0bfa0ef          	jal	800007e0 <panic>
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
