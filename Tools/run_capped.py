import os,signal,subprocess,sys
limit=int(sys.argv[1]);process=subprocess.Popen(sys.argv[2:],start_new_session=True)
try:result=process.wait(timeout=limit)
except subprocess.TimeoutExpired:
 print('7Peg QA exceeded its bounded execution time; preserving available evidence.',flush=True)
 os.killpg(process.pid,signal.SIGTERM)
 try:process.wait(timeout=10)
 except subprocess.TimeoutExpired:os.killpg(process.pid,signal.SIGKILL);process.wait()
 result=124
raise SystemExit(result)
