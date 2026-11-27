#!/usr/bin/env bash
set -euo pipefail
PKG="src/main/java/ma/enset/neuralnetwork"
TEST="src/test/java/ma/enset/neuralnetwork"
[[ -f pom.xml ]] || { echo "Run this from the project root (folder containing pom.xml)."; exit 1; }
mkdir -p "$PKG"/{model,activation,state,observer,decorator,aspect,factory,builder} "$TEST"

write() { mkdir -p "$(dirname "$1")"; cat > "$1"; }

write "$PKG/activation/ActivationFunction.java" <<'EOF'
package ma.enset.neuralnetwork.activation;
@FunctionalInterface public interface ActivationFunction { double activate(double x); }
EOF
write "$PKG/activation/Sigmoid.java" <<'EOF'
package ma.enset.neuralnetwork.activation;
public class Sigmoid implements ActivationFunction {
 public double activate(double x) { return 1.0/(1.0+Math.exp(-x)); }
}
EOF
write "$PKG/activation/Identity.java" <<'EOF'
package ma.enset.neuralnetwork.activation;
public class Identity implements ActivationFunction { public double activate(double x) { return x; } }
EOF
write "$PKG/activation/OldActivationFunction.java" <<'EOF'
package ma.enset.neuralnetwork.activation;
public class OldActivationFunction { public double compute(double x) { return Math.tanh(x); } }
EOF
write "$PKG/activation/ActivationAdapter.java" <<'EOF'
package ma.enset.neuralnetwork.activation;
import java.util.Objects;
public class ActivationAdapter implements ActivationFunction {
 private final OldActivationFunction old;
 public ActivationAdapter(OldActivationFunction old) { this.old=Objects.requireNonNull(old); }
 public double activate(double x) { return old.compute(x); }
}
EOF
write "$PKG/activation/VectorActivationFunction.java" <<'EOF'
package ma.enset.neuralnetwork.activation;
public interface VectorActivationFunction { double[] activate(double[] values); }
EOF
write "$PKG/activation/SoftMax.java" <<'EOF'
package ma.enset.neuralnetwork.activation;
public class SoftMax implements VectorActivationFunction {
 public double[] activate(double[] x) {
  if(x==null || x.length==0) throw new IllegalArgumentException("Empty vector");
  double max=java.util.Arrays.stream(x).max().orElse(0), sum=0;
  double[] y=new double[x.length];
  for(int i=0;i<x.length;i++){ y[i]=Math.exp(x[i]-max); sum+=y[i]; }
  for(int i=0;i<y.length;i++) y[i]/=sum;
  return y;
 }
}
EOF
write "$PKG/model/Connection.java" <<'EOF'
package ma.enset.neuralnetwork.model;
public class Connection {
 private final Neuron source,destination; private double weight;
 public Connection(Neuron s,Neuron d,double w){source=s;destination=d;setWeight(w);}
 public Neuron getSource(){return source;} public Neuron getDestination(){return destination;}
 public double getWeight(){return weight;}
 public void setWeight(double w){if(!Double.isFinite(w))throw new IllegalArgumentException("Invalid weight");weight=w;}
}
EOF
write "$PKG/model/Neuron.java" <<'EOF'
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
EOF
write "$PKG/model/Layer.java" <<'EOF'
package ma.enset.neuralnetwork.model;
public interface Layer { double[] forward(double[] inputs); int size(); }
EOF
write "$PKG/model/DenseLayer.java" <<'EOF'
package ma.enset.neuralnetwork.model;
import java.util.*;
public abstract class DenseLayer implements Layer {
 protected final List<Neuron> neurons;
 protected DenseLayer(List<Neuron> n){if(n==null||n.isEmpty())throw new IllegalArgumentException("Empty layer");neurons=new ArrayList<>(n);}
 public int size(){return neurons.size();}
 public List<Neuron> getNeurons(){return Collections.unmodifiableList(neurons);}
 public double[] forward(double[] x){double[] y=new double[neurons.size()];for(int i=0;i<y.length;i++)y[i]=neurons.get(i).calculate(x);return y;}
}
EOF
write "$PKG/model/InputLayer.java" <<'EOF'
package ma.enset.neuralnetwork.model;
public class InputLayer implements Layer {
 private final int size;
 public InputLayer(int size){if(size<1)throw new IllegalArgumentException();this.size=size;}
 public int size(){return size;}
 public double[] forward(double[] x){if(x.length!=size)throw new IllegalArgumentException("Expected "+size+" inputs");return java.util.Arrays.copyOf(x,x.length);}
}
EOF
write "$PKG/model/HiddenLayer.java" <<'EOF'
package ma.enset.neuralnetwork.model;
import java.util.List;
public class HiddenLayer extends DenseLayer { public HiddenLayer(List<Neuron> n){super(n);} }
EOF
write "$PKG/model/OutputLayer.java" <<'EOF'
package ma.enset.neuralnetwork.model;
import java.util.List;
public class OutputLayer extends DenseLayer { public OutputLayer(List<Neuron> n){super(n);} }
EOF
write "$PKG/state/NetworkState.java" <<'EOF'
package ma.enset.neuralnetwork.state;
import ma.enset.neuralnetwork.model.NeuralNetwork;
public interface NetworkState {
 String name();
 default void train(NeuralNetwork n){throw new IllegalStateException("train not allowed in "+name());}
 default double[] predict(NeuralNetwork n,double[] x){throw new IllegalStateException("Prediction requires Trained state");}
 default void fit(NeuralNetwork n){throw new IllegalStateException("fit not allowed in "+name());}
}
EOF
write "$PKG/state/ConstructionState.java" <<'EOF'
package ma.enset.neuralnetwork.state;
import ma.enset.neuralnetwork.model.NeuralNetwork;
public class ConstructionState implements NetworkState {
 public String name(){return "Construction";}
 public void fit(NeuralNetwork n){n.validateArchitecture();}
 public void train(NeuralNetwork n){n.setState(new TrainingState());n.completeTraining();}
}
EOF
write "$PKG/state/TrainingState.java" <<'EOF'
package ma.enset.neuralnetwork.state;
public class TrainingState implements NetworkState { public String name(){return "Training";} }
EOF
write "$PKG/state/TrainedState.java" <<'EOF'
package ma.enset.neuralnetwork.state;
import ma.enset.neuralnetwork.model.NeuralNetwork;
public class TrainedState implements NetworkState {
 public String name(){return "Trained";}
 public double[] predict(NeuralNetwork n,double[] x){return n.forward(x);}
 public void train(NeuralNetwork n){n.setState(new TrainingState());n.completeTraining();}
}
EOF
write "$PKG/observer/NetworkObserver.java" <<'EOF'
package ma.enset.neuralnetwork.observer;
import ma.enset.neuralnetwork.state.NetworkState;
public interface NetworkObserver { void onStateChanged(NetworkState state); }
EOF
write "$PKG/observer/Dashboard.java" <<'EOF'
package ma.enset.neuralnetwork.observer;
import ma.enset.neuralnetwork.state.NetworkState;
public class Dashboard implements NetworkObserver {
 public void onStateChanged(NetworkState s){System.out.println("[DASHBOARD] State: "+s.name());}
}
EOF
write "$PKG/decorator/LayerDecorator.java" <<'EOF'
package ma.enset.neuralnetwork.decorator;
import ma.enset.neuralnetwork.model.Layer;
public abstract class LayerDecorator implements Layer {
 protected final Layer decorated;
 protected LayerDecorator(Layer l){decorated=java.util.Objects.requireNonNull(l);}
 public int size(){return decorated.size();}
}
EOF
write "$PKG/decorator/NormalizationDecorator.java" <<'EOF'
package ma.enset.neuralnetwork.decorator;
import ma.enset.neuralnetwork.model.Layer;
public class NormalizationDecorator extends LayerDecorator {
 public NormalizationDecorator(Layer l){super(l);}
 public double[] forward(double[] x){
  double[] y=decorated.forward(x); double max=0;
  for(double v:y)max=Math.max(max,Math.abs(v));
  if(max!=0)for(int i=0;i<y.length;i++)y[i]/=max;
  return y;
 }
}
EOF
write "$PKG/decorator/DropoutDecorator.java" <<'EOF'
package ma.enset.neuralnetwork.decorator;
import ma.enset.neuralnetwork.model.Layer;
import java.util.Random;
public class DropoutDecorator extends LayerDecorator {
 private final double probability; private final Random random=new Random();
 public DropoutDecorator(Layer l,double p){super(l);if(p<0||p>=1)throw new IllegalArgumentException("p must be in [0,1)");probability=p;}
 public double[] forward(double[] x){double[] y=decorated.forward(x);for(int i=0;i<y.length;i++)if(random.nextDouble()<probability)y[i]=0;return y;}
}
EOF
write "$PKG/model/NeuralNetwork.java" <<'EOF'
package ma.enset.neuralnetwork.model;
import ma.enset.neuralnetwork.observer.NetworkObserver;
import ma.enset.neuralnetwork.state.*;
import java.util.*;
public class NeuralNetwork {
 private final List<Layer> layers=new ArrayList<>();
 private final List<NetworkObserver> observers=new ArrayList<>();
 private NetworkState state=new ConstructionState();
 public void addLayer(Layer l){if(!(state instanceof ConstructionState))throw new IllegalStateException("Cannot modify trained network");layers.add(Objects.requireNonNull(l));}
 public void addObserver(NetworkObserver o){observers.add(Objects.requireNonNull(o));}
 public void setState(NetworkState s){state=Objects.requireNonNull(s);for(NetworkObserver o:List.copyOf(observers))o.onStateChanged(s);}
 public NetworkState getState(){return state;}
 public void train(){state.train(this);} public void fit(){state.fit(this);}
 public double[] predict(double[] x){return state.predict(this,x);}
 /** Lifecycle demonstration only: no backpropagation/weight learning is implemented. */
 public void completeTraining(){setState(new TrainedState());}
 public void validateArchitecture(){
  if(layers.size()<2)throw new IllegalStateException("At least two layers required");
  for(int i=1;i<layers.size();i++)if(layers.get(i) instanceof DenseLayer d)
   for(Neuron n:d.getNeurons())if(n.getIncomingConnections().size()!=layers.get(i-1).size())
    throw new IllegalStateException("Every dense neuron needs one incoming connection per previous-layer neuron");
 }
 public double[] forward(double[] x){validateArchitecture();double[] y=layers.get(0).forward(x);for(int i=1;i<layers.size();i++)y=layers.get(i).forward(y);return y;}
}
EOF
write "$PKG/factory/LayerFactory.java" <<'EOF'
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
EOF
write "$PKG/builder/NeuralNetworkBuilder.java" <<'EOF'
package ma.enset.neuralnetwork.builder;
import ma.enset.neuralnetwork.model.*;
import java.util.*;
public class NeuralNetworkBuilder {
 private final List<Layer> layers=new ArrayList<>();
 public NeuralNetworkBuilder addLayer(Layer l){layers.add(Objects.requireNonNull(l));return this;}
 public NeuralNetwork build(){NeuralNetwork n=new NeuralNetwork();layers.forEach(n::addLayer);n.validateArchitecture();return n;}
}
EOF
write "$PKG/aspect/Loggable.java" <<'EOF'
package ma.enset.neuralnetwork.aspect;
import java.lang.annotation.*;
@Retention(RetentionPolicy.RUNTIME) @Target(ElementType.METHOD)
public @interface Loggable {}
EOF
write "$PKG/aspect/RequiresTrainedNetwork.java" <<'EOF'
package ma.enset.neuralnetwork.aspect;
import java.lang.annotation.*;
@Retention(RetentionPolicy.RUNTIME) @Target(ElementType.METHOD)
public @interface RequiresTrainedNetwork {}
EOF
write "$PKG/aspect/LoggingAspect.java" <<'EOF'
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
EOF
write "$PKG/aspect/SecurityAspect.java" <<'EOF'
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
EOF
write "$PKG/model/PredictionService.java" <<'EOF'
package ma.enset.neuralnetwork.model;
import ma.enset.neuralnetwork.aspect.RequiresTrainedNetwork;
import org.springframework.stereotype.Service;
@Service
public class PredictionService {
 @RequiresTrainedNetwork public double[] predict(NeuralNetwork n,double[] input){return n.predict(input);}
}
EOF
write "$PKG/NeuralNetworkApplication.java" <<'EOF'
package ma.enset.neuralnetwork;
import ma.enset.neuralnetwork.activation.Sigmoid;
import ma.enset.neuralnetwork.builder.NeuralNetworkBuilder;
import ma.enset.neuralnetwork.factory.LayerFactory;
import ma.enset.neuralnetwork.model.*;
import ma.enset.neuralnetwork.observer.Dashboard;
import org.springframework.boot.*;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
@SpringBootApplication
public class NeuralNetworkApplication {
 public static void main(String[] args){SpringApplication.run(NeuralNetworkApplication.class,args);}
 @Bean CommandLineRunner demo(){
  return args->{LayerFactory f=new LayerFactory();
   NeuralNetwork n=new NeuralNetworkBuilder().addLayer(new InputLayer(3))
    .addLayer(f.createHiddenLayer(5,3,new Sigmoid()))
    .addLayer(f.createOutputLayer(2,5,new Sigmoid())).build();
   n.addObserver(new Dashboard()); n.fit(); n.train();
   System.out.println("Prediction: "+java.util.Arrays.toString(n.predict(new double[]{0.5,0.3,0.8})));
  };
 }
}
EOF
write "$TEST/ActivationPatternsTest.java" <<'EOF'
package ma.enset.neuralnetwork;
import ma.enset.neuralnetwork.activation.*;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;
class ActivationPatternsTest {
 @Test void sigmoid(){assertEquals(.5,new Sigmoid().activate(0),1e-9);}
 @Test void identity(){assertEquals(2,new Identity().activate(2),1e-9);}
 @Test void adapter(){assertEquals(Math.tanh(.7),new ActivationAdapter(new OldActivationFunction()).activate(.7),1e-9);}
 @Test void softmaxSumsToOne(){assertEquals(1,java.util.Arrays.stream(new SoftMax().activate(new double[]{1,2,3})).sum(),1e-9);}
}
EOF
write "$TEST/NeuralNetworkTest.java" <<'EOF'
package ma.enset.neuralnetwork;
import ma.enset.neuralnetwork.activation.Sigmoid;
import ma.enset.neuralnetwork.builder.NeuralNetworkBuilder;
import ma.enset.neuralnetwork.factory.LayerFactory;
import ma.enset.neuralnetwork.model.*;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;
class NeuralNetworkTest {
 private NeuralNetwork create(){
  LayerFactory f=new LayerFactory();
  return new NeuralNetworkBuilder().addLayer(new InputLayer(3))
   .addLayer(f.createHiddenLayer(5,3,new Sigmoid()))
   .addLayer(f.createOutputLayer(2,5,new Sigmoid())).build();
 }
 @Test void startsInConstruction(){assertEquals("Construction",create().getState().name());}
 @Test void predictionBlockedBeforeTraining(){assertThrows(IllegalStateException.class,()->create().predict(new double[]{1,2,3}));}
 @Test void trainedNetworkPredictsTwoValues(){NeuralNetwork n=create();n.train();assertEquals(2,n.predict(new double[]{.1,.2,.3}).length);}
}
EOF

echo "Generated implementation. Running tests..."
mvn clean test
echo "SUCCESS: source files injected and tests passed."
echo "Run the demo with: mvn spring-boot:run"
