package ma.enset.neuralnetwork.model;
import java.util.*;
public abstract class DenseLayer implements Layer {
 protected final List<Neuron> neurons;
 protected DenseLayer(List<Neuron> n){if(n==null||n.isEmpty())throw new IllegalArgumentException("Empty layer");neurons=new ArrayList<>(n);}
 public int size(){return neurons.size();}
 public List<Neuron> getNeurons(){return Collections.unmodifiableList(neurons);}
 public double[] forward(double[] x){double[] y=new double[neurons.size()];for(int i=0;i<y.length;i++)y[i]=neurons.get(i).calculate(x);return y;}
}
