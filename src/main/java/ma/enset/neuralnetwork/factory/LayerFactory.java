package ma.enset.neuralnetwork.factory;
import ma.enset.neuralnetwork.activation.ActivationFunction;
import ma.enset.neuralnetwork.model.*;
import java.util.*;
/** Factory for creating fully connected hidden and output layers. */
public class LayerFactory {
 public HiddenLayer createHiddenLayer(int count,int previousSize,ActivationFunction f){return new HiddenLayer(create(count,previousSize,f));}
 public OutputLayer createOutputLayer(int count,int previousSize,ActivationFunction f){return new OutputLayer(create(count,previousSize,f));}
 private List<Neuron> create(int count,int previousSize,ActivationFunction f){
  if(count<1||previousSize<1)throw new IllegalArgumentException();
  Random r=new Random(42);List<Neuron> result=new ArrayList<>();
  for(int j=0;j<count;j++){Neuron dest=new Neuron(0,f);for(int i=0;i<previousSize;i++){Neuron src=new Neuron(0,f);dest.addIncoming(new Connection(src,dest,r.nextDouble()-0.5));}result.add(dest);}
  return result;
 }
}
