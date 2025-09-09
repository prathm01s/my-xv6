#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

#define NUM_PROCESSES 4
#define TEST_DURATION 1000  // Number of iterations

// Test CFS scheduler with different nice values
void
test_cfs_fairness(void)
{
  int pid[NUM_PROCESSES];
  int nice_values[NUM_PROCESSES] = {-10, 0, 10, 19};  // Different nice values
  
  printf("CFS Scheduler Test - Fairness with different nice values\n");
  printf("Creating %d processes with nice values: %d, %d, %d, %d\n", 
         NUM_PROCESSES, nice_values[0], nice_values[1], nice_values[2], nice_values[3]);
  
  for(int i = 0; i < NUM_PROCESSES; i++) {
    pid[i] = fork();
    if(pid[i] == 0) {
      // Child process
      // Set the nice value for this process
      setnice(nice_values[i]);
      
      printf("Process %d (nice %d) starting\n", getpid(), nice_values[i]);
      
      // Busy work to consume CPU time
      int counter = 0;
      for(int j = 0; j < TEST_DURATION; j++) {
        for(int k = 0; k < 10000; k++) {
          counter++;
        }
        if(j % 100 == 0) {
          printf("Process %d (nice %d): iteration %d, counter = %d\n", 
                 getpid(), nice_values[i], j, counter);
        }
      }
      
      printf("Process %d (nice %d) finished with counter = %d\n", 
             getpid(), nice_values[i], counter);
      exit(0);
    } else if(pid[i] < 0) {
      printf("Fork failed for process %d\n", i);
      exit(1);
    }
  }
  
  // Parent waits for all children
  for(int i = 0; i < NUM_PROCESSES; i++) {
    int status;
    wait(&status);
    printf("Child process completed with status %d\n", status);
  }
  
  printf("CFS fairness test completed\n");
}

// Test time slice calculation
void
test_time_slice_calculation(void)
{
  printf("\nCFS Time Slice Test\n");
  printf("Creating multiple processes to test dynamic time slice calculation\n");
  
  int num_procs = 3;
  int pid[3];
  
  for(int i = 0; i < num_procs; i++) {
    pid[i] = fork();
    if(pid[i] == 0) {
      // Child process - just do some work and report
      printf("Time slice test process %d (PID %d) starting\n", i, getpid());
      
      for(int j = 0; j < 500; j++) {
        for(int k = 0; k < 5000; k++) {
          // Busy work
        }
        if(j % 50 == 0) {
          printf("Time slice process %d: iteration %d\n", i, j);
        }
      }
      
      printf("Time slice test process %d finished\n", i);
      exit(0);
    }
  }
  
  // Parent waits for all children
  for(int i = 0; i < num_procs; i++) {
    wait(0);
  }
  
  printf("Time slice test completed\n");
}

// Test virtual runtime tracking by reading system stats
void
test_vruntime_tracking(void)
{
  printf("\nCFS Virtual Runtime Test\n");
  printf("Testing virtual runtime tracking...\n");
  
  int pid1 = fork();
  if(pid1 == 0) {
    // High priority process (negative nice)
    setnice(-10);
    printf("High priority process (PID %d, nice -10) starting\n", getpid());
    
    for(int i = 0; i < 300; i++) {
      for(int j = 0; j < 8000; j++) {
        // CPU intensive work
      }
      if(i % 30 == 0) {
        printf("High priority process: iteration %d\n", i);
      }
    }
    
    printf("High priority process finished\n");
    exit(0);
  }
  
  int pid2 = fork();
  if(pid2 == 0) {
    // Low priority process (positive nice)
    setnice(15);
    printf("Low priority process (PID %d, nice 15) starting\n", getpid());
    
    for(int i = 0; i < 300; i++) {
      for(int j = 0; j < 8000; j++) {
        // CPU intensive work
      }
      if(i % 30 == 0) {
        printf("Low priority process: iteration %d\n", i);
      }
    }
    
    printf("Low priority process finished\n");
    exit(0);
  }
  
  // Parent waits for both children
  wait(0);
  wait(0);
  
  printf("Virtual runtime test completed\n");
}

// Test preemption behavior
void
test_preemption(void)
{
  printf("\nCFS Preemption Test\n");
  printf("Testing preemption with timer interrupts...\n");
  
  int pid = fork();
  if(pid == 0) {
    // Child process that should be preempted
    printf("Preemption test process (PID %d) starting\n", getpid());
    
    int counter = 0;
    for(int i = 0; i < 2000; i++) {
      for(int j = 0; j < 1000; j++) {
        counter++;
      }
      if(i % 200 == 0) {
        printf("Preemption test: iteration %d, counter = %d\n", i, counter);
      }
    }
    
    printf("Preemption test process finished with counter = %d\n", counter);
    exit(0);
  }
  
  // Parent process competing for CPU
  printf("Parent process competing for CPU...\n");
  int parent_counter = 0;
  for(int i = 0; i < 1000; i++) {
    for(int j = 0; j < 1000; j++) {
      parent_counter++;
    }
    if(i % 100 == 0) {
      printf("Parent process: iteration %d, counter = %d\n", i, parent_counter);
    }
  }
  
  wait(0);  // Wait for child
  printf("Preemption test completed\n");
}

int
main(int argc, char *argv[])
{
  printf("=== CFS (Completely Fair Scheduler) Test Suite ===\n");
  
  if(argc > 1) {
    // Run specific test based on argument
    if(strcmp(argv[1], "fairness") == 0) {
      test_cfs_fairness();
    } else if(strcmp(argv[1], "timeslice") == 0) {
      test_time_slice_calculation();
    } else if(strcmp(argv[1], "vruntime") == 0) {
      test_vruntime_tracking();
    } else if(strcmp(argv[1], "preemption") == 0) {
      test_preemption();
    } else {
      printf("Usage: cfstest [fairness|timeslice|vruntime|preemption]\n");
      exit(1);
    }
  } else {
    // Run all tests
    test_cfs_fairness();
    test_time_slice_calculation();
    test_vruntime_tracking();
    test_preemption();
  }
  
  printf("\n=== CFS Test Suite Completed ===\n");
  exit(0);
}
