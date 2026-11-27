package ma.enset.neuralnetwork.aspect;
import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.*;
import org.springframework.stereotype.Component;
@Aspect @Component
public class LoggingAspect {
 @Around("execution(* ma.enset.neuralnetwork..*(..)) && !within(ma.enset.neuralnetwork.aspect..*)")
 public Object log(ProceedingJoinPoint p)throws Throwable{
  long start=System.nanoTime();System.out.println("[LOG] "+p.getSignature().toShortString());
  try{return p.proceed();}finally{System.out.println("[LOG] completed in "+((System.nanoTime()-start)/1_000_000.0)+" ms");}
 }
}
