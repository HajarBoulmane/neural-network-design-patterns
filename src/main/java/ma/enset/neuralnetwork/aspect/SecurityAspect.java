package ma.enset.neuralnetwork.aspect;
import ma.enset.neuralnetwork.model.NeuralNetwork;
import org.aspectj.lang.JoinPoint;
import org.aspectj.lang.annotation.*;
import org.springframework.stereotype.Component;
@Aspect @Component
public class SecurityAspect {
 @Before("@annotation(ma.enset.neuralnetwork.aspect.RequiresTrainedNetwork)")
 public void check(JoinPoint p){
  for(Object arg:p.getArgs())if(arg instanceof NeuralNetwork n && !"Trained".equals(n.getState().name()))
   throw new SecurityException("Operation requires a trained network");
 }
}
