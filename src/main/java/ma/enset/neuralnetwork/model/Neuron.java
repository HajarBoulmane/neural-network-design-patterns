package ma.enset.neuralnetwork.model;
import ma.enset.neuralnetwork.activation.ActivationFunction;
import java.util.*;
public class Neuron {
 private double bias; private ActivationFunction activation; private final List<Connection> incoming=new ArrayList<>();
 public Neuron(double bias,ActivationFunction activation){this.bias=bias;this.activation=Objects.requireNonNull(activation);}
 public void addIncoming(Connection c){if(c.getDestination()!=this)throw new IllegalArgumentException("Wrong destination");incoming.add(c);}
 public double calculate(double[] inputs){
  if(inputs.length!=incoming.size())throw new IllegalArgumentException("Input/connection count mismatch");
  double sum=bias; for(int i=0;i<inputs.length;i++)sum+=inputs[i]*incoming.get(i).getWeight();
  return activation.activate(sum);
 }
 public double getBias(){return bias;} public void setBias(double b){bias=b;}
 public void setActivationFunction(ActivationFunction a){activation=Objects.requireNonNull(a);}
 public List<Connection> getIncomingConnections(){return Collections.unmodifiableList(incoming);}
}
